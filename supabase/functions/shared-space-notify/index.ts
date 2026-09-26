// Edge Function: shared-space-notify
//
// تُستدعى عبر triggers الـmigration 020 (notify_shared_space_event) بعد
// أحداث المساحة المشتركة: عضو جديد انضم، مصروف جديد، تسوية مؤكَّدة.
// تبعث push حقيقي لكل الأعضاء النشطين عدا الفاعل نفسه.
//
// نفس بنية shared-rent-notify تماماً (نفس الأسرار، نفس التحقق من
// Authorization) — الفرق الوحيد: مستلمون متعدّدون (N-1 عضو) بدل طرف
// واحد، فنجيبهم هون من shared_space_members لا من الـtrigger.

import { createClient } from 'jsr:@supabase/supabase-js@2';
import { JWT } from 'npm:google-auth-library@^10';

type SpaceEvent = 'member_joined' | 'expense_added' | 'settlement_confirmed';

interface Payload {
  event: SpaceEvent;
  space_id: string;
  actor_user_id: string | null;
  details: Record<string, unknown>;
}

interface SpaceRow {
  id: string;
  name: string;
}

interface MemberRow {
  id: string;
  user_id: string;
  display_name: string;
}

Deno.serve(async (req: Request) => {
  const authHeader = req.headers.get('Authorization') ?? '';
  const expected = `Bearer ${Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''}`;
  if (authHeader !== expected) {
    return new Response('Unauthorized', { status: 401 });
  }

  const payload: Payload = await req.json();
  const supabaseAdmin = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);

  const [{ data: space }, { data: members }] = await Promise.all([
    supabaseAdmin.from('shared_spaces').select('id, name').eq('id', payload.space_id).maybeSingle<SpaceRow>(),
    supabaseAdmin.from('shared_space_members').select('id, user_id, display_name').eq('space_id', payload.space_id).eq('status', 'active'),
  ]);
  if (!space) return new Response('ignored: space not found', { status: 200 });

  const membersList = (members ?? []) as MemberRow[];
  const recipients = membersList.filter((m) => m.user_id !== payload.actor_user_id).map((m) => m.user_id);
  if (recipients.length === 0) return new Response('ignored: no recipient', { status: 200 });

  const actorMember = membersList.find((m) => m.user_id === payload.actor_user_id);
  const actorName = firstName(actorMember?.display_name ?? '') || 'أحد الأعضاء';
  const message = compose(payload, space, actorName);
  if (!message) return new Response('ignored: event has no message', { status: 200 });

  const { data: tokenRows } = await supabaseAdmin.from('fcm_tokens').select('token').in('user_id', recipients);
  if (!tokenRows || tokenRows.length === 0) {
    return new Response('no device tokens for recipients', { status: 200 });
  }

  const accessToken = await getAccessToken({
    clientEmail: Deno.env.get('FIREBASE_CLIENT_EMAIL')!,
    privateKey: Deno.env.get('FIREBASE_PRIVATE_KEY')!.replace(/\\n/g, '\n'),
  });
  const projectId = Deno.env.get('FIREBASE_PROJECT_ID')!;

  const results = await Promise.all(
    tokenRows.map((row) =>
      sendToToken({
        projectId,
        accessToken,
        token: row.token as string,
        title: message.title,
        body: message.body,
        data: { route: `/spaces/shared/${space.id}`, type: 'shared_space', event: payload.event },
      }),
    ),
  );

  const staleTokens = results.filter((result) => result.status === 'invalid').map((result) => result.token);
  if (staleTokens.length > 0) {
    await supabaseAdmin.from('fcm_tokens').delete().in('token', staleTokens);
  }

  const sentCount = results.filter((result) => result.status === 'sent').length;
  return Response.json({ sent: sentCount, failed: results.length - sentCount, staleRemoved: staleTokens.length });
});

function compose(payload: Payload, space: SpaceRow, actorName: string): { title: string; body: string } | null {
  const details = payload.details ?? {};
  switch (payload.event) {
    case 'member_joined':
      return { title: `انضمّ عضو جديد إلى ${space.name}`, body: `${firstName(String(details.display_name ?? '')) || 'عضو'} انضمّ للمساحة.`, };
    case 'expense_added': {
      const amount = money(details.amount);
      const title = truncate(String(details.title ?? ''), 60);
      if (details.is_gift === true) return { title: `${space.name}`, body: `${actorName} أضاف «${title}» (${amount} د.أ) — هديّة بلا ذمّة.` };
      return { title: space.name, body: `${actorName} أضاف مصروف «${title}» بقيمة ${amount} د.أ.` };
    }
    case 'settlement_confirmed':
      return { title: `تسوية في ${space.name}`, body: `${actorName} أكّد تحويل ${money(details.amount)} د.أ.` };
  }
  return null;
}

function firstName(name: string): string {
  return name.trim().split(/\s+/)[0] ?? '';
}

function money(value: unknown): string {
  const number = typeof value === 'number' ? value : Number(value);
  return Number.isFinite(number) ? number.toFixed(2) : '';
}

function truncate(text: string, max = 60): string {
  return text.length > max ? `${text.slice(0, max - 1)}…` : text;
}

async function sendToToken(options: {
  projectId: string;
  accessToken: string;
  token: string;
  title: string;
  body: string;
  data: Record<string, string>;
}): Promise<{ token: string; status: 'sent' | 'failed' | 'invalid' }> {
  const res = await fetch(`https://fcm.googleapis.com/v1/projects/${options.projectId}/messages:send`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${options.accessToken}` },
    body: JSON.stringify({ message: { token: options.token, notification: { title: options.title, body: options.body }, data: options.data } }),
  });
  if (res.status >= 200 && res.status < 300) return { token: options.token, status: 'sent' };
  const errorBody = await res.json().catch(() => null);
  const errorCode = errorBody?.error?.details?.[0]?.errorCode as string | undefined;
  if (errorCode === 'UNREGISTERED' || errorCode === 'INVALID_ARGUMENT') {
    return { token: options.token, status: 'invalid' };
  }
  return { token: options.token, status: 'failed' };
}

function getAccessToken(options: { clientEmail: string; privateKey: string }): Promise<string> {
  return new Promise((resolve, reject) => {
    const jwtClient = new JWT({ email: options.clientEmail, key: options.privateKey, scopes: ['https://www.googleapis.com/auth/firebase.messaging'] });
    jwtClient.authorize((err, tokens) => {
      if (err) {
        reject(err);
        return;
      }
      resolve(tokens!.access_token!);
    });
  });
}
