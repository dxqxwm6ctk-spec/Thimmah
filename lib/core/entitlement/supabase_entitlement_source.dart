import 'package:supabase_flutter/supabase_flutter.dart';

import '../supabase/supabase_client.dart';
import 'entitlement_state.dart';

/// يقرأ حالة الاستحقاق من مصدر ثانٍ بجانب RevenueCat SDK، لا بديل
/// عنه. موجودة كواجهة منفصلة حتى نقدر نختبر منطق `EntitlementController`
/// (متى يعتمد على هالمصدر) بلا اتصال Supabase حقيقي.
///
/// **لماذا مصدر ثانٍ لا بديل**: RevenueCat يبقى مصدر الحقيقة لأي
/// اشتراك حقيقي عبر المتجر (تجديد تلقائي، استرجاع، إلغاء). لكن جدول
/// `entitlements` بـSupabase موجود أصلاً بالمخطّط كقناة كتابة-من-
/// الخادم-فقط (RLS: قراءة فقط للعميل — `entitlements_read_owner`،
/// راجع `003_firebase_jwt_rls.sql`) لمنح استحقاق يدوي (حساب اختباري،
/// هدية، تعويض) بلا مرور بمتجر حقيقي. القراءة آمنة تماماً: أي كتابة
/// لهالجدول من العميل مرفوضة أصلاً بـRLS، فقراءتها هون لا تفتح أي
/// ثغرة — القيمة اللي توصل كانت مكتوبة سلفاً من صلاحية service_role
/// مباشرة على القاعدة.
abstract interface class EntitlementSource {
  Future<EntitlementState?> read(String uid);
}

class SupabaseEntitlementSource implements EntitlementSource {
  SupabaseEntitlementSource([this._client]);

  /// عميل مُمرَّر صراحة (للاختبار)، أو `null` ليُقرأ `supabaseClient`
  /// **عند كل نداء `read()`** لا عند الإنشاء — `Supabase.instance`
  /// يرمي لو Supabase ما انهيّأ بعد، وإنشاء `EntitlementController`
  /// (وبالتالي هالكائن) بيصير قبل أي تهيئة بسياقات كثيرة (كل اختبار
  /// موجود اليوم، وأي مستخدم شغّل التطبيق بلا مفاتيح Supabase).
  final SupabaseClient? _client;

  /// يرجّع حالة Pro من الجدول، أو `null` لو ما في صف أو حصل خطأ —
  /// الغياب هون **ما يعني مجاني**، يعني "هالمصدر ما عنده رأي"، حتى
  /// `EntitlementController` يعتمد فقط على RevenueCat بهالحالة.
  @override
  Future<EntitlementState?> read(String uid) async {
    if (!isSupabaseReady) return null;
    try {
      final client = _client ?? supabaseClient;
      final row = await client.from('entitlements').select().eq('user_id', uid).maybeSingle();
      if (row == null) return null;
      final status = row['status'] as String?;
      if (status != 'pro') return null;
      final expiresAtRaw = row['expires_at'] as String?;
      final expiresAt = expiresAtRaw == null ? null : DateTime.tryParse(expiresAtRaw);
      // استحقاق يدوي بتاريخ انتهاء ماضٍ ما يُحتسب Pro — نفس منطق
      // RevenueCat تبع انتهاء الاشتراك.
      if (expiresAt != null && expiresAt.isBefore(DateTime.now())) return null;
      return EntitlementState(
        status: EntitlementStatus.pro,
        productId: row['product_id'] as String?,
        expiresAt: expiresAt,
        willRenew: row['will_renew'] as bool? ?? false,
      );
    } on PostgrestException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
