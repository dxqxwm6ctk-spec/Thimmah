import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_controller.dart';

/// وضع الحساب: فردي (الافتراضي، سلوك التطبيق الحالي بلا أي تغيير) أو
/// منشأة (يستبدل بعض شاشات التنقّل السفلي بشاشات الأعمال). تبديل
/// الوضع **لا يحذف بيانات الوضع الآخر** — كل من People وCustomers/
/// Invoices مخزَّنة بمفاتيح SharedPreferences منفصلة تماماً.
enum AccountMode { individual, business }

const accountModeKey = 'thimmah.accountMode.v1';

/// `StateProvider` عمداً لا `Provider` عادي — نفس سبب
/// `hasSeenOnboardingProvider` بـ`onboarding_screen.dart`: الراوتر
/// وTabs التنقّل السفلي لازم يشوفوا التبديل فوراً وبشكل تفاعلي بلا
/// إعادة تشغيل التطبيق، فالقيمة لازم تتغيّر بالذاكرة متزامنة مع الكتابة.
final accountModeProvider = StateProvider<AccountMode>((ref) {
  final preferences = ref.watch(sharedPreferencesProvider);
  try {
    final raw = preferences.getString(accountModeKey);
    return AccountMode.values.firstWhere((mode) => mode.name == raw, orElse: () => AccountMode.individual);
  } catch (_) {
    return AccountMode.individual;
  }
});
