import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors/sync_failure_reporter.dart';
import '../supabase/supabase_client.dart';

/// طبقة رفيعة فوق هوية Firebase الحالية — موجودة حتى نقدر نختبر
/// [AccountDeletionService] (ترتيب حذف الجداول، معالجة الفشل) بلا
/// حساب Firebase حقيقي، عبر تعويضها بتطبيق وهمي بالاختبار.
abstract interface class CurrentIdentity {
  /// uid تبع المستخدم الحالي، أو null لو ما في حدا مسجّل دخوله.
  String? get uid;

  /// يحذف حساب المصادقة نفسه. بيرمي [FirebaseAuthException] لو رفضت
  /// Firebase الحذف (مثلاً `requires-recent-login`).
  Future<void> deleteCurrentUser();
}

class FirebaseCurrentIdentity implements CurrentIdentity {
  FirebaseCurrentIdentity([FirebaseAuth? auth]) : _auth = auth ?? FirebaseAuth.instance;
  final FirebaseAuth _auth;

  @override
  String? get uid => _auth.currentUser?.uid;

  @override
  Future<void> deleteCurrentUser() async {
    final user = _auth.currentUser;
    if (user == null) throw const FormatException('ما في حساب مسجّل دخول');
    await user.delete();
  }
}

/// يحذف كل صفوف جدول تطابق قيمة عمود معيّن — طبقة رفيعة فوق
/// `SupabaseClient.from(table).delete().eq(column, value)`، موجودة حتى
/// نقدر نختبر ترتيب حذف [AccountDeletionService] للجداول ومعالجتها
/// للفشل بلا تقليد بروتوكول `Future` تبع `PostgrestFilterBuilder`
/// الحقيقي (معقّد وهش بالاختبار).
abstract interface class RowDeleter {
  Future<void> deleteWhere({required String table, required String column, required String value});
}

/// يلغي كل الدُّيون المشتركة النشطة اللي [uid] طرف فيها — **بلا حذف**.
///
/// موجودة منفصلة عن [RowDeleter] لأن العملية مختلفة جوهرياً: حذف
/// `shared_debts` بيمسح تاريخ الطرف الثاني الباقي كلياً (مخالف صريح
/// لمبدأ التصميم "لا تحذف سجل الطرف الآخر بصمت" — راجع وثيقة
/// التصميم STEP 15). التحديث لـ`status = 'cancelled'` وحده يحفظ
/// السجل ويعلّم بوضوح إنه الطرف المُنشئ/المشارك حذف حسابه.
abstract interface class SharedDebtCanceller {
  Future<void> cancelSharedDebtsFor(String uid);
}

class SupabaseRowDeleter implements RowDeleter {
  SupabaseRowDeleter([SupabaseClient? client]) : _client = client;
  final SupabaseClient? _client;

  @override
  Future<void> deleteWhere({required String table, required String column, required String value}) async {
    if (_client == null && !isSupabaseReady) return;
    await (_client ?? supabaseClient).from(table).delete().eq(column, value);
  }
}

class SupabaseSharedDebtCanceller implements SharedDebtCanceller {
  SupabaseSharedDebtCanceller([SupabaseClient? client]) : _client = client;
  final SupabaseClient? _client;

  @override
  Future<void> cancelSharedDebtsFor(String uid) async {
    if (_client == null && !isSupabaseReady) return;
    await (_client ?? supabaseClient)
        .from('shared_debts')
        .update({'status': 'cancelled'})
        .eq('status', 'active')
        .or('created_by_user_id.eq.$uid,counterparty_user_id.eq.$uid');
  }
}

/// يحذف كل بيانات المستخدم السحابية وهويّته عند Firebase.
///
/// **الهوية عند Firebase حصراً** — Supabase Auth ما بينستعمل إطلاقاً
/// بهالمشروع (`auth.jwt()->>'sub'` هو uid تبع Firebase، مو
/// `supabaseClient.auth.currentUser` اللي بيضل `null` دايماً لأنه ما في
/// جلسة Supabase Auth حقيقية). أي كود هون لازم ياخد الـuid من
/// [CurrentIdentity]، لا من `_client.auth`.
class AccountDeletionService {
  AccountDeletionService({RowDeleter? rowDeleter, CurrentIdentity? identity, SharedDebtCanceller? sharedDebtCanceller})
    : _rows = rowDeleter ?? SupabaseRowDeleter(),
      _identity = identity ?? FirebaseCurrentIdentity(),
      _sharedDebts = sharedDebtCanceller ?? SupabaseSharedDebtCanceller();
  final RowDeleter _rows;
  final CurrentIdentity _identity;
  final SharedDebtCanceller _sharedDebts;

  /// كل الجداول اللي RLS بيسمح للعميل يحذف منها (سياسة `for all`).
  ///
  /// **مرتّبة بترتيب الاعتماديات**: الجداول اللي عندها foreign key بلا
  /// `on delete cascade`/`set null` نحو `finance_categories`/`accounts`
  /// (`finance_transactions`, `bills`, `subscriptions`, `budgets`,
  /// `templates`, `recurring_transactions`) لازم تنحذف **قبل** الجدولين
  /// المرجوعين، وإلا بترمي foreign key violation. `people` بالآخر لأن
  /// حذفها بيكسّح `transactions` تلقائياً (`on delete cascade`).
  ///
  /// **`entitlements` و`audit_log` مش هون عمداً**: RLS بيسمح لهم بالقراءة
  /// فقط للعميل (استحقاق يُكتب من الخادم حصراً، وسجل تدقيق إضافة-فقط) —
  /// حذفهم يحتاج مسار خادم بمفتاح service_role، غير موجود بعد. هالصفوف
  /// بتضل يتيمة بعد حذف الحساب لحد ما ينبنى هالمسار.
  static const _clientDeletableTables = [
    'finance_transactions',
    'bills',
    'subscriptions',
    'budgets',
    'templates',
    'recurring_transactions',
    'finance_categories',
    'accounts',
    'goals',
    'people',
  ];

  Future<void> deleteAccount() async {
    final uid = _identity.uid;
    if (uid == null) throw const FormatException('ما في حساب مسجّل دخول');

    for (final table in _clientDeletableTables) {
      try {
        await _rows.deleteWhere(table: table, column: 'user_id', value: uid);
      } catch (error, stackTrace) {
        // بلا هالسطر، فشل حذف جدول معيّن (RLS، قيد foreign key، شبكة)
        // كان بيظهر للمستخدم كرسالة عامة بلا أي أثر يوضّح أي جدول
        // بالضبط فشل — بنسجّل اسم الجدول مع الاستثناء الحقيقي.
        reportSyncFailure('AccountDeletionService.deleteAccount:$table', error, stackTrace);
        rethrow;
      }
    }
    // إلغاء الدُّيون المشتركة **قبل** حذف profiles — لو الطرف الآخر
    // كان يشوف دَيناً "نشطاً" مع حساب حذفناه للتو بلا أي إشارة، هذا
    // نسخة أخرى من "فشل صامت بيانات مالية" اللي هالتطبيق كله مبني
    // على تجنّبه. `shared_debts` نفسها **ما تنحذف** — تاريخ الطرف
    // الآخر يضل كامل (راجع وثيقة التصميم STEP 15).
    try {
      await _sharedDebts.cancelSharedDebtsFor(uid);
    } catch (error, stackTrace) {
      reportSyncFailure('AccountDeletionService.deleteAccount:sharedDebts', error, stackTrace);
      rethrow;
    }

    try {
      await _rows.deleteWhere(table: 'profiles', column: 'id', value: uid);
    } catch (error, stackTrace) {
      reportSyncFailure('AccountDeletionService.deleteAccount:profiles', error, stackTrace);
      rethrow;
    }

    // حذف الهوية نفسها — بلا هالسطر الحساب يضل قابلاً لتسجيل الدخول
    // بعد "حذفه". لو رفضت Firebase الحذف (`requires-recent-login` بعد
    // جلسة قديمة)، بترمي FirebaseAuthException والبيانات السحابية
    // أصلاً انمسحت فوق — ما منعيد المحاولة تلقائياً، المستخدم بيرجع
    // يسجّل دخول ويجرّب الحذف مرة ثانية.
    try {
      await _identity.deleteCurrentUser();
    } catch (error, stackTrace) {
      reportSyncFailure('AccountDeletionService.deleteAccount:firebaseUser', error, stackTrace);
      rethrow;
    }
  }
}

final accountDeletionServiceProvider = Provider<AccountDeletionService>(
  (ref) => AccountDeletionService(),
);
