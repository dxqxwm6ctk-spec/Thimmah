// Edge Function: shared-debt-notify
//
// تُستدعى تلقائياً عبر trigger على القاعدة (migration 015 —
// shared_debt_invitations_notify) عند أي INSERT جديد بجدول
// shared_debt_invitations. تجيب توكنات FCM تبع كل أجهزة المدعو من
// fcm_tokens وتبعث إشعار push حقيقي لكل جهاز — هاد يقفل الفجوة اللي
// كانت موجودة: إرسال دعوة دَين مشترك كان بيحصل بصمت تام من منظور
// المدعو (ولا إشعار نظام، بس شاشة يفتحها بنفسه ليشوفها).
//
// المصدر المرجعي لهيكل هالكود: توثيق Supabase الرسمي لإشعارات FCM
// عبر Edge Functions (Firebase service account JWT → FCM HTTP v1 API).
// عُدّل هون ليقرأ من fcm_tokens (صف لكل جهاز، لا عمود واحد بجدول
// profiles) ويبعث لكل أجهزة المستخدم لا جهاز واحد، ويجيب اسم المُرسِل
// ومبلغ الدَّين لمحتوى إشعار حقيقي بدل نص عام، ويضيف data.route
// لفتح تفاصيل الدَّين مباشرة عند النقر على الإشعار (راجع
// push_notification_service.dart بالعميل).
//
// أسرار مطلوبة (supabase secrets set، راجع README.md لهالمجلد):
//   FIREBASE_PROJECT_ID، FIREBASE_CLIENT_EMAIL، FIREBASE_PRIVATE_KEY
// (الثلاثة من نفس ملف مفتاح خدمة Firebase — Project Settings ›
// Service Accounts › Generate new private key — لا يُخزَّن الملف نفسه
// بالمستودع أبداً، فقط القيم الثلاث كأسرار منفصلة).
//
// ⚠️ اكتُشف أثناء الربط الفعلي (لا افتراض نظري): هالمشروع مرحَّل
// لنظام مفاتيح Supabase الجديد. SUPABASE_SERVICE_ROLE_KEY داخل بيئة
// الدالة **مش** الـJWT القديم (اللي تشوفه بلوحة Settings › API تحت
// "service_role" أحياناً) — هو فعلياً المفتاح الجديد بصيغة
// `sb_secret_...`. تحقّقت من هذا مباشرة بنشر نسخة تشخيصية مؤقتة من
// الدالة قرأت القيمتين وقارنتهما حياً على الإنتاج قبل ما أثبّت
// المقارنة هون.

import { createClient } from 'jsr:@supabase/supabase-js@2';
import { JWT } from 'npm:google-auth-library@^10';

interface SharedDebtInvitationRow {
  id: string;
  shared_debt_id: string;
  inviter_user_id: string;
  invitee_user_id: string;
  status: string;
}

interface WebhookPayload {
  type: 'INSERT';
  table: string;
  record: SharedDebtInvitationRow;
  schema: 'public';
}

Deno.serve(async (req: Request) => {
  // نتحقّق من الطلب بمقارنة Authorization مع SUPABASE_SERVICE_ROLE_KEY
  // (القيمة الفعلية الحديثة — sb_secret_...، لا الـJWT القديم، راجع
  // الملاحظة أعلاه) بدل ما نثق بأي طلب POST وصل، حتى لو المسار نفسه
  // غير معلن للعامة (دفاع إضافي بسيط).
  const authHeader = req.headers.get('Authorization') ?? '';
  const expected = `Bearer ${Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''}`;
  if (authHeader !== expected) {
    return new Response('Unauthorized', { status: 401 });
  }

  const payload: WebhookPayload = await req.json();
  if (payload.table !== 'shared_debt_invitations' || payload.type !== 'INSERT') {
    return new Response('ignored', { status: 200 });
  }
  const invitation = payload.record;
  if (invitation.status !== 'pending') {
    return new Response('ignored: not a pending invitation', { status: 200 });
  }

  const supabaseAdmin = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  );

  const [{ data: tokenRows }, { data: inviterProfile }, { data: debt }] = await Promise.all([
    supabaseAdmin.from('fcm_tokens').select('token').eq('user_id', invitation.invitee_user_id),
    supabaseAdmin.from('profiles').select('display_name').eq('id', invitation.inviter_user_id).maybeSingle(),
    supabaseAdmin.from('shared_debts').select('original_amount, description').eq('id', invitation.shared_debt_id).maybeSingle(),
  ]);

  if (!tokenRows || tokenRows.length === 0) {
    // المدعو ما عنده أي جهاز مسجّل توكن — حالة طبيعية (أول مرة يدخل
    // بعد، أو عطّل الإشعارات)، مش خطأ. الإشعار داخل التطبيق
    // (shared_debt_notification.dart بالعميل) يضل يشتغل بغض النظر.
    return new Response('no device tokens for invitee', { status: 200 });
  }

  const inviterName = inviterProfile?.display_name?.trim();
  const amount = debt?.original_amount as number | undefined;
  const title = inviterName ? `دعوة من ${inviterName}` : 'دعوة لمشاركة دَين';
  const body = amount ? `دعاك لمشاركة دَين بقيمة ${amount.toFixed(2)} د.أ` : 'عندك دعوة جديدة لمشاركة دَين';

  const accessToken = await getAccessToken({
    clientEmail: Deno.env.get('FIREBASE_CLIENT_EMAIL')!,
    privateKey: Deno.env.get('FIREBASE_PRIVATE_KEY')!.replace(/\\n/g, '\n'),
  });
  const projectId = Deno.env.get('FIREBASE_PROJECT_ID')!;

  // مسار التنقّل داخل التطبيق — العميل (push_notification_service.dart)
  // يقرأ data.route حرفياً ويفتحه عبر go_router بلا أي تفسير إضافي،
  // بغض النظر هل الإشعار وصل والتطبيق بالمقدّمة أو الخلفية أو مغلق
  // تماماً (الحالات الثلاث موحَّدة بمجرى واحد بالعميل). المدعو يقدر
  // يفتح هالمسار بالذات وهو لسا ما قبل الدعوة — RLS (migration 012)
  // تسمح له يقرأ الدَّين المعلّق نفسه تحديداً لهالغرض.
  const route = `/shared-debts/${invitation.shared_debt_id}`;

  const results = await Promise.all(
    tokenRows.map((row) =>
      sendToToken({
        projectId,
        accessToken,
        token: row.token as string,
        title,
        body,
        data: { route, type: 'shared_debt_invitation', invitationId: invitation.id, sharedDebtId: invitation.shared_debt_id },
      }),
    ),
  );

  // توكن مرفوض (UNREGISTERED — الجهاز أزال التطبيق أو ألغى الإذن)
  // ينضاف تنظيفه هون بدل ما يضل يتراكم ويفشل بصمت كل مرة لاحقة.
  const staleTokens = results
    .filter((result) => result.status === 'invalid')
    .map((result) => result.token);
  if (staleTokens.length > 0) {
    await supabaseAdmin.from('fcm_tokens').delete().in('token', staleTokens);
  }

  const sentCount = results.filter((result) => result.status === 'sent').length;
  return Response.json({ sent: sentCount, failed: results.length - sentCount, staleRemoved: staleTokens.length });
});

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
        // `data` (لا `notification` فقط) هو اللي العميل يقرأه لمسار
        // التنقّل — راجع onMessageOpenedApp/getInitialMessage بـ
        // push_notification_service.dart. كل قيم data لازم تكون
        // نصوص حرفياً (FCM ترفض أي نوع تاني بهالحقل).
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
