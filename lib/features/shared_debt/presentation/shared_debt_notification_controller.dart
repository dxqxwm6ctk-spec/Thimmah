import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/settings/settings_controller.dart';
import 'shared_debt_controller.dart';
import 'shared_debt_notification.dart';

/// قائمة الإشعارات المشتقة من حالة الدَّين المشترك الحالية — تُعاد
/// حسابها تلقائياً مع أي تغيير على `sharedDebtControllerProvider`
/// (بما فيه تحديثات Realtime).
final sharedDebtNotificationsProvider = Provider<List<SharedDebtNotification>>((ref) {
  final auth = ref.watch(authControllerProvider);
  final uid = auth.status == AuthStatus.authenticated ? auth.user?.uid : null;
  if (uid == null) return const [];
  final state = ref.watch(sharedDebtControllerProvider).valueOrNull;
  if (state == null) return const [];
  return deriveSharedDebtNotifications(invitations: state.invitations, debts: state.debts, currentUid: uid);
});

/// وقت آخر فتح لشاشة الإشعارات — محلي بحت على الجهاز (`SharedPreferences`)،
/// لا عمود بالقاعدة.
///
/// **لماذا محلي لا بالقاعدة**: "مقروء/غير مقروء" هون مفهوم عرض على
/// جهاز واحد، مش حالة بيانات مشتركة بين الطرفين (بعكس `status` تبع
/// الدعوة نفسها، اللي هو حالة حقيقية يشوفها الطرفان). تخزينها بالقاعدة
/// يعني جدول/عمود جديد وRLS إضافية لشي بصري بحت — نفس مبدأ
/// `SettingsState` المحلي بالكامل.
final _lastSeenKey = 'thimmah.sharedDebtNotifications.lastSeen';

final sharedDebtNotificationsLastSeenProvider = StateNotifierProvider<_LastSeenController, DateTime?>((ref) {
  return _LastSeenController(ref.watch(sharedPreferencesProvider));
});

class _LastSeenController extends StateNotifier<DateTime?> {
  _LastSeenController(this._preferences) : super(_read(_preferences));
  final SharedPreferences _preferences;

  static DateTime? _read(SharedPreferences preferences) {
    final raw = preferences.getString(_lastSeenKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> markSeenNow() async {
    final now = DateTime.now();
    state = now;
    await _preferences.setString(_lastSeenKey, now.toIso8601String());
  }
}

/// عدد الإشعارات الأحدث من آخر فتح للشاشة — للشارة (badge) على جرس
/// الإشعارات بالرئيسية.
final sharedDebtUnreadCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(sharedDebtNotificationsProvider);
  final lastSeen = ref.watch(sharedDebtNotificationsLastSeenProvider);
  if (lastSeen == null) return notifications.length;
  return notifications.where((notification) {
    final occurredAt = notification.occurredAt;
    return occurredAt != null && occurredAt.isAfter(lastSeen);
  }).length;
});
