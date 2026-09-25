// Edge Function: shared-rent-notify
//
// تُستدعى عبر triggers الـmigration 018 (notify_shared_rent_event) بعد
// أحداث العقد المشترك بين مؤجّر ومستأجر: قبول الدعوة، طلب تصحيح،
// إبلاغ بدفع، تأكيد/رفض، طلب جديد، ردّ على طلب، إيقاف المشاركة.
// تبعث push حقيقي للطرف الآخر فقط (لا للفاعل نفسه) على كل أجهزته
// المسجّلة بـfcm_tokens.
//
// نفس بنية shared-debt-notify تماماً (نفس الأسرار، نفس التحقق من
// Authorization مقابل SUPABASE_SERVICE_ROLE_KEY بصيغة sb_secret_...،
// نفس تنظيف التوكنات الباطلة) — راجع ملاحظاتها هناك.
//
// data.route مسار go_router يفتحه العميل عند النقر. مسارات الإيجار
// المحلية مختلفة بين جهازي الطرفين (معرّف العقد المحلي مختلف)، فالمسار
// يحمل معرّف العقد المشترك: /rent/shared/<id> — والعميل يترجمه لعقده
// المحلي (RentSharedRedirectScreen).

import { createClient } from 'jsr:@supabase/supabase-js@2';
import { JWT } from 'npm:google-auth-library@^10';

type RentEvent =
  | 'invite_accepted'
  | 'invite_flagged'
  | 'sharing_stopped'
  | 'payment_reported'
  | 'payment_recorded'
  | 'payment_confirmed'
  | 'payment_rejected'
  | 'request_created'
  | 'request_updated';

interface Payload {
  event: RentEvent;
  contract_id: string;
  actor_user_id: string | null;
  details: Record<string, unknown>;
}

interface ContractRow {
  id: string;
  landlord_user_id: string;
  tenant_user_id: string | null;
  landlord_name: string;
  tenant_name: string;
  property_name: string;
  share_receipts: boolean;
}

const MONTHS = ['كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول'];

Deno.serve(async (req: Request) => {
  const authHeader = req.headers.get('Authorization') ?? '';
  const expected = `Bearer ${Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''}`;
  if (authHeader !== expected) {
    return new Response('Unauthorized', { status: 401 });
  }

  const payload: Payload = await req.json();
  const supabaseAdmin = createClient(Deno.env.get('SUPABASE_URL')!, Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!);

  const { data: contract } = await supabaseAdmin
    .from('shared_rent_contracts')
    .select('id, landlord_user_id, tenant_user_id, landlord_name, tenant_name, property_name, share_receipts')
    .eq('id', payload.contract_id)
    .maybeSingle<ContractRow>();
  if (!contract) return new Response('ignored: contract not found', { status: 200 });

  // المستلم = عضو العقد اللي مش هو الفاعل. طلب التصحيح يرسله مستأجر
  // لسا مش عضو، فالمستلم الوحيد هو المؤجّر.
  const members = [contract.landlord_user_id, contract.tenant_user_id].filter((uid): uid is string => !!uid);
  const recipients = members.filter((uid) => uid !== payload.actor_user_id);
  if (recipients.length === 0) return new Response('ignored: no recipient', { status: 200 });

  const message = compose(payload, contract);
  if (!message) return new Response('ignored: event has no message', { status: 200 });

  const { data: tokenRows } = await supabaseAdmin.from('fcm_tokens').select('token').in('user_id', recipients);
  if (!tokenRows || tokenRows.length === 0) {
    return new Response('no device tokens for recipient', { status: 200 });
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
        data: { route: message.route, type: 'shared_rent', event: payload.event, sharedContractId: contract.id },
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

function compose(payload: Payload, contract: ContractRow): { title: string; body: string; route: string } | null {
  const details = payload.details ?? {};
  const actorIsLandlord = payload.actor_user_id === contract.landlord_user_id;
  const landlord = firstName(contract.landlord_name) || 'المؤجّر';
  const tenant = firstName(contract.tenant_name) || 'المستأجر';
  const actor = actorIsLandlord ? landlord : tenant;
  const property = contract.property_name;
  const base = `/rent/shared/${contract.id}`;
  const month = monthName(details.period as string | undefined);
  const amount = money(details.amount);

  switch (payload.event) {
    case 'invite_accepted':
      return { title: 'تمّ ربط العقد', body: `${tenant} قبل الدعوة وربط عقد ${property}.`, route: base };
    case 'invite_flagged':
      return { title: `طلب تصحيح على دعوة ${property}`, body: String(details.note ?? 'المعلومات غير صحيحة'), route: base };
    case 'sharing_stopped':
      return { title: `توقّفت مشاركة ${property}`, body: `أوقف ${actor} المشاركة. نسختك من العقد والإيصالات باقية عندك.`, route: base };
    case 'payment_reported':
      return { title: 'بانتظار تأكيدك', body: `${tenant} أبلغ بدفع إيجار ${month}${amount ? ` (${amount} د.أ)` : ''}.`, route: base };
    case 'payment_recorded':
      return { title: `تمّ استلام إيجار ${month}`, body: `سجّل ${landlord} استلام ${amount} د.أ${contract.share_receipts ? ' — الإيصال جاهز.' : '.'}`, route: base };
    case 'payment_confirmed':
      return { title: 'تمّ تأكيد دفعتك', body: `أكّد ${landlord} استلام إيجار ${month}.${contract.share_receipts ? ' الإيصال جاهز.' : ''}`, route: base };
    case 'payment_rejected':
      return { title: `لم تصل دفعة ${month}`, body: `${landlord} يقول إن دفعة ${month} لم تصله. راجع التفاصيل.`, route: base };
    case 'request_created':
      return requestCreated(details, { actor, landlord, property, base });
    case 'request_updated':
      return requestUpdated(details, { actor, base });
  }
  return null;
}

function requestCreated(details: Record<string, unknown>, ctx: { actor: string; landlord: string; property: string; base: string }) {
  const kind = details.kind as string;
  const requestPayload = (details.payload ?? {}) as Record<string, unknown>;
  const description = truncate(String(details.description ?? ''));
  const requestsRoute = `${ctx.base}?to=requests`;
  switch (kind) {
    case 'maintenance':
      return { title: `طلب صيانة من ${ctx.actor}`, body: description || ctx.property, route: requestsRoute };
    case 'postpone':
      return {
        title: 'طلب تأجيل دفعة',
        body: `${ctx.actor} يطلب تأجيل دفعة ${monthName(requestPayload.period as string | undefined)} إلى ${dayMonth(requestPayload.to as string | undefined)}.`,
        route: requestsRoute,
      };
    case 'renewal':
      return {
        title: `اقتراح تجديد من ${ctx.landlord}`,
        body: `تجديد عقد ${ctx.property} بإيجار ${money(requestPayload.rent)} د.أ شهرياً.`,
        route: `${ctx.base}?to=renewal&request=${details.request_id}`,
      };
    case 'deposit':
      return { title: 'تسوية التأمين جاهزة', body: `راجع خصومات تأمين ${ctx.property} ووافق أو اعترض.`, route: `${ctx.base}?to=deposit&request=${details.request_id}` };
    default:
      return {
        title: requestPayload.topic === 'renewal' ? `${ctx.actor} يرغب بتجديد العقد` : `طلب جديد من ${ctx.actor}`,
        body: description || ctx.property,
        route: requestsRoute,
      };
  }
}

function requestUpdated(details: Record<string, unknown>, ctx: { actor: string; base: string }) {
  const kind = details.kind as string;
  const status = details.status as string;
  const reply = String(details.reply ?? '').trim();
  const requestPayload = (details.payload ?? {}) as Record<string, unknown>;
  // اقتراح مستبدَل بآخر معدّل — الإدراج الجديد يبعث إشعاره بنفسه. عَلم
  // بالحمولة لا نص الردّ، حتى يعمل بغض النظر عن لغة الواجهة.
  if (requestPayload.replaced === true) return null;
  const route = kind === 'renewal'
    ? `${ctx.base}?to=renewal&request=${details.request_id}`
    : kind === 'deposit'
      ? `${ctx.base}?to=deposit&request=${details.request_id}`
      : `${ctx.base}?to=requests`;
  const withReply = (text: string) => (reply ? `${text} — «${truncate(reply)}»` : text);
  switch (status) {
    case 'accepted':
      if (kind === 'renewal') return { title: 'قُبل التجديد', body: `قبل ${ctx.actor} تجديد العقد. أُنشئت الدفعات الجديدة.`, route };
      if (kind === 'deposit') return { title: 'تمّت تسوية التأمين', body: `وافق ${ctx.actor} على التسوية وأُغلق العقد.`, route };
      if (kind === 'postpone') return { title: 'قُبل التأجيل', body: `الموعد الجديد لدفعة ${monthName(requestPayload.period as string | undefined)}: ${dayMonth(requestPayload.to as string | undefined)}.`, route };
      return { title: 'قُبل طلبك', body: withReply(`ردّ ${ctx.actor} على طلبك.`), route };
    case 'rejected':
      return { title: kind === 'renewal' ? 'رُفض اقتراح التجديد' : 'رُفض الطلب', body: withReply(`ردّ ${ctx.actor}.`), route };
    case 'in_progress':
      return { title: 'طلبك قيد المتابعة', body: withReply(`${ctx.actor} يتابع طلبك.`), route };
    case 'done':
      return { title: 'تمّ طلبك', body: withReply(`أغلق ${ctx.actor} الطلب.`), route };
    case 'countered':
      return { title: 'عرض مضاد على التجديد', body: withReply(`يقترح ${ctx.actor} ${money(requestPayload.counter_rent)} د.أ شهرياً.`), route };
    case 'disputed':
      return { title: 'اعتراض على بند في التسوية', body: withReply(`اعترض ${ctx.actor} على بند من خصومات التأمين.`), route };
  }
  return null;
}

function firstName(name: string | null | undefined): string {
  return (name ?? '').trim().split(/\s+/)[0] ?? '';
}

function monthName(date: string | undefined): string {
  if (!date) return '';
  const month = Number(date.slice(5, 7));
  return MONTHS[month - 1] ?? '';
}

function dayMonth(date: string | undefined): string {
  if (!date) return '';
  return `${Number(date.slice(8, 10))} ${monthName(date)}`;
}

function money(value: unknown): string {
  const number = typeof value === 'number' ? value : Number(value);
  return Number.isFinite(number) ? number.toFixed(2) : '';
}

function truncate(text: string, max = 90): string {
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
    body: JSON.stringify({
      message: {
        token: options.token,
        notification: { title: options.title, body: options.body },
        data: options.data,
      },
    }),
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
    const jwtClient = new JWT({
      email: options.clientEmail,
      key: options.privateKey,
      scopes: ['https://www.googleapis.com/auth/firebase.messaging'],
    });
    jwtClient.authorize((err, tokens) => {
      if (err) {
        reject(err);
        return;
      }
      resolve(tokens!.access_token!);
    });
  });
}
