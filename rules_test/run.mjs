// اختبارات قواعد أمان Firestore.
//
// القواعد هي الحد الأمني الوحيد اللي ما بيقدر العميل يتجاوزه، فلازم
// تنفحص فعلياً لا بالقراءة. بتنشغّل على المحاكي:
//   firebase emulators:exec --only firestore "node rules_test/run.mjs"
import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, setDoc, getDoc, deleteDoc } from 'firebase/firestore';
import { readFileSync } from 'node:fs';

const env = await initializeTestEnvironment({
  projectId: 'demo-thimmah',
  firestore: { rules: readFileSync('firestore.rules', 'utf8'), host: '127.0.0.1', port: 8412 },
});

const alice = env.authenticatedContext('alice').firestore();
const mallory = env.authenticatedContext('mallory').firestore();
const anon = env.unauthenticatedContext().firestore();

let passed = 0, failed = 0;
async function check(name, fn) {
  try { await fn(); console.log(`  PASS  ${name}`); passed++; }
  catch (e) { console.log(`  FAIL  ${name}\n        ${e.message.split('\n')[0]}`); failed++; }
}

const person = { name: 'سالم', initials: 'س', colorValue: 1 };
const tx = { amount: 100, direction: 'owedToMe', kind: 'debt', note: 'دين', date: '2026-01-01' };

console.log('\n— العزل بين المستخدمين —');
await check('المستخدم يكتب بشجرته', () =>
  assertSucceeds(setDoc(doc(alice, 'users/alice/people/p1'), person)));
await check('مستخدم آخر ما بيقرأ بيانات غيره', () =>
  assertFails(getDoc(doc(mallory, 'users/alice/people/p1'))));
await check('مستخدم آخر ما بيكتب ببيانات غيره', () =>
  assertFails(setDoc(doc(mallory, 'users/alice/people/p2'), person)));
await check('غير المسجّل ممنوع تماماً', () =>
  assertFails(getDoc(doc(anon, 'users/alice/people/p1'))));

console.log('\n— حماية الملكية —');
await check('إنشاء مستند المستخدم بـuid مطابق', () =>
  assertSucceeds(setDoc(doc(alice, 'users/alice'), { uid: 'alice' })));
await check('ممنوع إنشاؤه بـuid مزوّر', () =>
  assertFails(setDoc(doc(alice, 'users/alice'), { uid: 'mallory' })));
await check('ممنوع تغيير uid بعد الإنشاء', () =>
  assertFails(setDoc(doc(alice, 'users/alice'), { uid: 'mallory' })));

console.log('\n— التحقق من الحقول —');
await check('مبلغ موجب مقبول', () =>
  assertSucceeds(setDoc(doc(alice, 'users/alice/people/p1/transactions/t1'), tx)));
await check('مبلغ سالب مرفوض', () =>
  assertFails(setDoc(doc(alice, 'users/alice/people/p1/transactions/t2'), { ...tx, amount: -5 })));
await check('مبلغ صفر مرفوض', () =>
  assertFails(setDoc(doc(alice, 'users/alice/people/p1/transactions/t3'), { ...tx, amount: 0 })));
await check('مبلغ خرافي مرفوض', () =>
  assertFails(setDoc(doc(alice, 'users/alice/people/p1/transactions/t4'), { ...tx, amount: 1e12 })));
await check('اتجاه غير معروف مرفوض', () =>
  assertFails(setDoc(doc(alice, 'users/alice/people/p1/transactions/t5'), { ...tx, direction: 'whatever' })));
await check('نوع غير معروف مرفوض', () =>
  assertFails(setDoc(doc(alice, 'users/alice/people/p1/transactions/t6'), { ...tx, kind: 'gift' })));
await check('اسم فاضي مرفوض', () =>
  assertFails(setDoc(doc(alice, 'users/alice/people/p9'), { ...person, name: '' })));
await check('اسم طويل جداً مرفوض', () =>
  assertFails(setDoc(doc(alice, 'users/alice/people/p10'), { ...person, name: 'ا'.repeat(200) })));

console.log('\n— عدم تغيير تاريخ العملية —');
await check('ممنوع تعديل تاريخ عملية موجودة', () =>
  assertFails(setDoc(doc(alice, 'users/alice/people/p1/transactions/t1'), { ...tx, date: '2020-01-01' })));
await check('تعديل المبلغ بنفس التاريخ مسموح', () =>
  assertSucceeds(setDoc(doc(alice, 'users/alice/people/p1/transactions/t1'), { ...tx, amount: 150 })));

console.log('\n— البنية المالية —');
await check('كتابة finance/meta مسموحة', () =>
  assertSucceeds(setDoc(doc(alice, 'users/alice/finance/meta'), { accounts: [] })));
await check('مستند finance عشوائي مرفوض', () =>
  assertFails(setDoc(doc(alice, 'users/alice/finance/hack'), { x: 1 })));
await check('سجل مالي بمبلغ صالح مقبول', () =>
  assertSucceeds(setDoc(doc(alice, 'users/alice/finance/records/transactions/f1'), { amount: 10 })));
await check('سجل مالي بمبلغ سالب مرفوض', () =>
  assertFails(setDoc(doc(alice, 'users/alice/finance/records/transactions/f2'), { amount: -1 })));
await check('مجموعة مالية غير معروفة مرفوضة', () =>
  assertFails(setDoc(doc(alice, 'users/alice/finance/records/secrets/f3'), { amount: 1 })));
await check('المستند المالي القديم مرفوض نهائياً (clean break)', () =>
  assertFails(setDoc(doc(alice, 'users/alice/data/finance'), { version: 1 })));
await check('قراءة المستند القديم مرفوضة كمان', () =>
  assertFails(getDoc(doc(alice, 'users/alice/data/finance'))));

console.log('\n— الاستحقاق (الاشتراك) —');
await check('العميل ما بيقدر يكتب مستند الاستحقاق', () =>
  assertFails(setDoc(doc(alice, 'users/alice/entitlement/current'),
    { status: 'active', productId: 'lifetime' })));
await check('ولا حتى يعدّله بـmerge', () =>
  assertFails(setDoc(doc(alice, 'users/alice/entitlement/current'),
    { status: 'active' }, { merge: true })));
await check('المالك بيقدر يقرأ استحقاقه', () =>
  assertSucceeds(getDoc(doc(alice, 'users/alice/entitlement/current'))));
await check('مستخدم آخر ما بيقرأ استحقاق غيره', () =>
  assertFails(getDoc(doc(mallory, 'users/alice/entitlement/current'))));
await check('ممنوع زرع isPro على مستند المستخدم', () =>
  assertFails(setDoc(doc(alice, 'users/alice'),
    { uid: 'alice', isPro: true }, { merge: true })));
await check('ممنوع زرع proUntil كمان', () =>
  assertFails(setDoc(doc(alice, 'users/alice'),
    { uid: 'alice', proUntil: '2099-01-01' }, { merge: true })));
await check('تحديث عادي لمستند المستخدم لسا مسموح', () =>
  assertSucceeds(setDoc(doc(alice, 'users/alice'),
    { uid: 'alice', displayName: 'سالم' }, { merge: true })));

console.log('\n— الذمّة المشتركة (مقفولة لحد ما تنبني) —');
// الميزة مخطّط لها بـdocs/shared-thimmah.md، وما خفّفنا ولا قاعدة
// تحضيراً إلها. هدول الاختبارات بيثبّتوا إنها مقفولة فعلاً — لو انفتحت
// بلا قواعد صلاحيات صريحة، بيصير أي مستخدم يقرأ ويكتب سجلات غيره.
await check('كتابة سجل مشترك مرفوضة', () =>
  assertFails(setDoc(doc(alice, 'sharedThimmah/s1'),
    { ownerId: 'alice', members: { alice: 'owner' } })));
await check('قراءة سجل مشترك مرفوضة', () =>
  assertFails(getDoc(doc(alice, 'sharedThimmah/s1'))));
await check('معاملة داخل سجل مشترك مرفوضة', () =>
  assertFails(setDoc(doc(alice, 'sharedThimmah/s1/transactions/t1'), tx)));
await check('ممنوع زرع نفسك عضواً بسجل غيرك', () =>
  assertFails(setDoc(doc(mallory, 'sharedThimmah/s1'),
    { members: { mallory: 'owner' } }, { merge: true })));

console.log('\n— المجموعات غير المعروفة —');
await check('مجموعة جذرية جديدة مرفوضة', () =>
  assertFails(setDoc(doc(alice, 'entitlements/alice'), { pro: true })));
await check('مجموعة فرعية غير معرّفة مرفوضة', () =>
  assertFails(setDoc(doc(alice, 'users/alice/secret/x'), { a: 1 })));

console.log(`\nنجح ${passed} — فشل ${failed}\n`);
await env.cleanup();
process.exit(failed === 0 ? 0 : 1);
