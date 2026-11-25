import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// عنصر واحد بشريط المنصّات المتحركة بشاشة البداية — اسم توضيحي + أيقونة
/// تمثّله. هاي قائمة زخرفية بحتة لتوحي بـ"خدمات مالية متعددة" بصرياً،
/// **مش** إعلان عن جهات فعلية متكاملة مع ذمّة (التطبيق دفتر شخصي محلي
/// بلا أي تكامل بنكي حقيقي حالياً) — لهيك الأسماء هون مصطلحات مالية
/// عامة مرتبطة بميزات ذمّة نفسها (النقد، الأشخاص، الخطط...) لا أسماء
/// بنوك أو منصّات حقيقية.
@immutable
class FinancialPlatform {
  const FinancialPlatform({required this.name, required this.icon});

  final String name;
  final IconData icon;
}

/// يبني صفوف الكبسولات بلغة الواجهة الحالية.
///
/// **لازم تنبني وقت العرض (لا `const` عامة)**: الأسماء مترجمة، فلو
/// انبنت مرة وحدة كقائمة ثابتة بتضل بلغة أول تشغيل وما بتتبدّل لما
/// المستخدم يغيّر اللغة — وهذا بالضبط العطل اللي كان موجود.
List<List<FinancialPlatform>> buildSplashPlatformRows(AppLocalizations l10n) {
  final all = [
    FinancialPlatform(name: l10n.platformCash, icon: Icons.account_balance_wallet_rounded),
    FinancialPlatform(name: l10n.platformPeople, icon: Icons.people_alt_rounded),
    FinancialPlatform(name: l10n.platformPlans, icon: Icons.event_note_rounded),
    FinancialPlatform(name: l10n.platformInvoices, icon: Icons.receipt_long_rounded),
    // ليس `Icons.savings` — بترسم حصّالة على شكل خنزير، غير مناسبة
    // ثقافياً. `trending_up` بتوصّل "التوفير/النمو" بلا أي إيحاء.
    FinancialPlatform(name: l10n.platformSavings, icon: Icons.trending_up_rounded),
    FinancialPlatform(name: l10n.platformTransfers, icon: Icons.swap_horiz_rounded),
    FinancialPlatform(name: l10n.platformBudget, icon: Icons.pie_chart_rounded),
    FinancialPlatform(name: l10n.platformSubscriptions, icon: Icons.autorenew_rounded),
    FinancialPlatform(name: l10n.platformWallet, icon: Icons.credit_card_rounded),
    FinancialPlatform(name: l10n.platformReports, icon: Icons.insights_rounded),
    FinancialPlatform(name: l10n.platformDebts, icon: Icons.handshake_rounded),
    FinancialPlatform(name: l10n.platformGoals, icon: Icons.flag_rounded),
    FinancialPlatform(name: l10n.platformReceipts, icon: Icons.document_scanner_rounded),
    FinancialPlatform(name: l10n.platformReminders, icon: Icons.notifications_active_rounded),
    FinancialPlatform(name: l10n.platformAccounts, icon: Icons.account_balance_rounded),
  ];

  // خمس مجموعات مأخوذة من نفس المصدر لكن بترتيب مختلف لكل صف، حتى
  // الصفوف تبين متنوعة بصرياً بدل تكرار حرفي.
  return [
    [all[0], all[3], all[6], all[9], all[12]],
    [all[1], all[4], all[7], all[10], all[13]],
    [all[2], all[5], all[8], all[11], all[14]],
    [all[3], all[0], all[9], all[6], all[1]],
    [all[4], all[7], all[2], all[10], all[5]],
  ];
}
