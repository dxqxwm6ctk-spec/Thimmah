import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../ads/ad_config.dart';
import '../supabase/supabase_client.dart';
import '../theme/app_theme.dart';
import 'entitlement_controller.dart';

/// ميزات التطبيق وتصنيفها: مجانية أو Pro.
///
/// سبب وجود هالتعداد بدل `if (isPro)` منثورة بالكود: لما يكون التصنيف
/// بمكان واحد، سؤال «شو بيصير للمستخدم لما ينتهي اشتراكه؟» بينجاوب
/// بقراءة ملف واحد. والأهم إن نقل ميزة من Pro لمجاني (أو العكس) بيصير
/// تعديل سطر واحد، لا مطاردة شروط متفرقة بعشر شاشات.
///
/// **الفلسفة**: بيانات المستخدم المالية ما بتنحجب أبداً. المجاني بيشمل
/// كل الإدارة المالية الأساسية محلياً، والنسخ الاحتياطي اليدوي،
/// والاستيراد والتصدير. Pro بيضيف الراحة (مزامنة، تقارير، تصدير متقدم)
/// — مش بيفتح قفل بيانات المستخدم نفسها.
enum PremiumFeature {
  /// مزامنة لحظية بين الأجهزة.
  cloudSync(
    title: 'المزامنة السحابية',
    description: 'عدّل من جهاز وشوف التعديل على باقي أجهزتك فوراً',
    icon: Icons.sync_rounded,
    requiresCloud: true,
  ),

  /// الوصول من أكثر من جهاز بنفس الحساب.
  multiDevice(
    title: 'تعدّد الأجهزة',
    description: 'نفس بياناتك على الجوال والتابلت',
    icon: Icons.devices_rounded,
    requiresCloud: true,
  ),

  /// تقارير شهرية وسنوية مفصّلة.
  advancedReports(
    title: 'التقارير المتقدمة',
    description: 'تقارير شهرية وسنوية تبيّن وين راحت مصاريفك',
    icon: Icons.insights_rounded,
  ),

  /// تصدير كشف بصيغة PDF.
  pdfExport(
    title: 'تقارير PDF',
    description: 'صدّر كشف ذممك بملف مرتب جاهز للمشاركة',
    icon: Icons.picture_as_pdf_outlined,
  ),

  /// تصدير بصيغة CSV/Excel.
  csvExport(
    title: 'تصدير CSV و Excel',
    description: 'افتح بياناتك بأي برنامج جداول',
    icon: Icons.table_chart_outlined,
  ),

  /// وسوم وفلاتر متقدمة — **مش مبنية بعد** (البحث والفلترة الحالية
  /// بشاشات المال أساسية ومجانية؛ هذي لفلاتر مركّبة إضافية لاحقاً).
  advancedFilters(
    title: 'الوسوم والفلاتر المتقدمة',
    description: 'صنّف ذممك بوسوم وابحث فيها بدقة',
    icon: Icons.sell_outlined,
    implemented: false,
  ),

  /// خطة سداد الديون (الأصغر أولاً / الأكبر أولاً).
  debtPlanner(
    title: 'خطة سداد الديون',
    description: 'رتّب سداد ديونك واعرف كم شهر يلزمك تتخلّص منها',
    icon: Icons.route_outlined,
  ),

  /// توقّع التدفق النقدي 30/60/90 يوم.
  forecasting(
    title: 'توقّع التدفق النقدي',
    description: 'شوف رصيدك المتوقَّع قدّام بناءً على التزاماتك المعروفة',
    icon: Icons.trending_up_rounded,
  ),

  /// اتجاه صافي المركز المالي عبر الزمن.
  netWorthHistory(
    title: 'اتجاه صافي المركز',
    description: 'تابع تطوّر صافي مركزك المالي شهراً بعد شهر',
    icon: Icons.show_chart_rounded,
  ),

  /// دَين مشترك بين مستخدمين — v1 (راجع lib/features/shared_debt).
  sharedThimmah(
    title: 'الذمّة المشتركة',
    description: 'دَين مشترك بينك وبين شخص ثاني، بتشوفوا تعديلاته سوا',
    icon: Icons.group_outlined,
    requiresCloud: true,
  ),

  /// تصوير الفواتير وقراءتها آلياً (OCR) وأرشفتها.
  receiptCapture(
    title: 'مسح الفواتير',
    description: 'صوّر فاتورتك وخلّي التطبيق يقرأ التاجر والمبلغ والتاريخ تلقائياً',
    icon: Icons.document_scanner_outlined,
  ),

  /// التقاط عمليات الدفع تلقائياً (رسائل البنك، تطبيقات البنوك، Apple Pay).
  /// لصق الرسالة يدوياً وتأكيد العمليات بيضلوا مجانيين.
  autoCapture(
    title: 'الالتقاط التلقائي',
    description: 'رسائل البنك وApple Pay بتوصل لذمّتي جاهزة، وإنت بس بتأكّد',
    icon: Icons.auto_awesome_rounded,
  ),

  /// بتنعرض بس لما النسخة فيها إعلانات فعلاً (راجع `AdConfig`).
  noAds(
    title: 'بدون إعلانات',
    description: 'استعمل ذمّة بلا أي إعلان',
    icon: Icons.block_rounded,
  );

  const PremiumFeature({
    required this.title,
    required this.description,
    required this.icon,
    this.implemented = true,
    this.requiresCloud = false,
  });

  final String title;
  final String description;
  final IconData icon;

  /// هل الميزة مبنية فعلاً؟
  ///
  /// الميزات غير المبنية ما بتنعرض بالـPaywall. الإعلان عن ميزة مش
  /// موجودة بيخالف شروط المتجرين وبيخلّي المستخدم يدفع لشي ما بيلاقيه —
  /// وهذا سبب رفض شائع بمراجعة آبل.
  final bool implemented;

  /// بتحتاج Supabase شغّال. طول ما [enableSupabase] مطفي، الميزة ما
  /// بتشتغل عند حدا — فما بتنعلن وما بتنباع.
  final bool requiresCloud;

  /// مبنية **وشغّالة بهالنسخة**.
  bool get available => implemented && (!requiresCloud || enableSupabase) && (this != noAds || AdConfig.enabled);
}

/// عنوان الميزة بلغة الواجهة.
String premiumFeatureTitle(AppLocalizations l10n, PremiumFeature feature) => switch (feature) {
  PremiumFeature.cloudSync => l10n.pfCloudSyncTitle,
  PremiumFeature.multiDevice => l10n.pfMultiDeviceTitle,
  PremiumFeature.advancedReports => l10n.pfAdvancedReportsTitle,
  PremiumFeature.pdfExport => l10n.pfPdfExportTitle,
  PremiumFeature.csvExport => l10n.pfCsvExportTitle,
  PremiumFeature.advancedFilters => l10n.pfAdvancedFiltersTitle,
  PremiumFeature.debtPlanner => l10n.pfDebtPlannerTitle,
  PremiumFeature.forecasting => l10n.pfForecastingTitle,
  PremiumFeature.netWorthHistory => l10n.pfNetWorthHistoryTitle,
  PremiumFeature.sharedThimmah => l10n.pfSharedThimmahTitle,
  PremiumFeature.receiptCapture => l10n.pfReceiptCaptureTitle,
  PremiumFeature.autoCapture => l10n.pfAutoCaptureTitle,
  PremiumFeature.noAds => l10n.pfNoAdsTitle,
};

/// وصف الميزة بلغة الواجهة.
String premiumFeatureDescription(AppLocalizations l10n, PremiumFeature feature) => switch (feature) {
  PremiumFeature.cloudSync => l10n.pfCloudSyncDesc,
  PremiumFeature.multiDevice => l10n.pfMultiDeviceDesc,
  PremiumFeature.advancedReports => l10n.pfAdvancedReportsDesc,
  PremiumFeature.pdfExport => l10n.pfPdfExportDesc,
  PremiumFeature.csvExport => l10n.pfCsvExportDesc,
  PremiumFeature.advancedFilters => l10n.pfAdvancedFiltersDesc,
  PremiumFeature.debtPlanner => l10n.pfDebtPlannerDesc,
  PremiumFeature.forecasting => l10n.pfForecastingDesc,
  PremiumFeature.netWorthHistory => l10n.pfNetWorthHistoryDesc,
  PremiumFeature.sharedThimmah => l10n.pfSharedThimmahDesc,
  PremiumFeature.receiptCapture => l10n.pfReceiptCaptureDesc,
  PremiumFeature.autoCapture => l10n.pfAutoCaptureDesc,
  PremiumFeature.noAds => l10n.pfNoAdsDesc,
};

/// الميزات اللي بتنعرض بالـPaywall: المبنية فقط.
List<PremiumFeature> get advertisablePremiumFeatures =>
    [PremiumFeature.autoCapture, ...PremiumFeature.values.where((feature) => feature != PremiumFeature.autoCapture)].where((feature) => feature.available).toList();

/// هل يقدر المستخدم يوصل لهالميزة؟
///
/// نقطة الفحص الوحيدة بالتطبيق. أي شاشة بدها تعرف إذا ميزة متاحة
/// بتسأل هون، فما بينتشر `isPro` بالواجهات.
///
/// ملاحظة أمنية: هذا فحص واجهة — بيقرر شو بينعرض، مش شو بينحمى.
/// الحماية الحقيقية بـSupabase RLS وبالتحقق من الخادم. مستخدم عدّل
/// التطبيق بيقدر يتجاوز هالفحص، بس ما بيقدر يكتب ولا بايت بالسحابة.
final featureAccessProvider = Provider.family<bool, PremiumFeature>((ref, feature) {
  if (!feature.available) return false;
  return ref.watch(isProProvider);
});

/// غلاف بيعرض المحتوى للمشترك وبديلاً مقفلاً لغيره.
///
/// الاستعمال:
/// ```dart
/// FeatureGate(
///   feature: PremiumFeature.pdfExport,
///   child: PdfExportButton(),
/// )
/// ```
class FeatureGate extends ConsumerWidget {
  const FeatureGate({
    super.key,
    required this.feature,
    required this.child,
    this.locked,
  });

  final PremiumFeature feature;

  /// المحتوى للمشترك.
  final Widget child;

  /// بديل مخصّص لغير المشترك. لو `null` بينعرض [LockedFeatureCard].
  final Widget? locked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(featureAccessProvider(feature))) return child;
    return locked ?? LockedFeatureCard(feature: feature);
  }
}

/// بطاقة «هذه الميزة بـPro» مع دعوة للترقية.
///
/// النبرة مقصودة: بتوضّح الفايدة وبتفتح الـPaywall، بلا إلحاح ولا
/// إيحاء إن بيانات المستخدم صارت رهينة.
class LockedFeatureCard extends StatelessWidget {
  const LockedFeatureCard({super.key, required this.feature, this.compact = false});

  final PremiumFeature feature;

  /// نسخة مختصرة بسطر واحد — للاستعمال جوا القوائم.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final l10n = AppLocalizations.of(context);
    final title = premiumFeatureTitle(l10n, feature);
    if (compact) {
      return ListTile(
        leading: Icon(feature.icon, color: AppTheme.brassOn(brightness)),
        title: Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(feature.available ? l10n.proAvailableWith : l10n.proFeatureOff, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        trailing: Icon(Icons.lock_outline_rounded, size: 20, color: AppTheme.brassOn(brightness)),
        onTap: feature.available ? () => context.push('/pro') : null,
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge), border: Border.all(color: AppTheme.proBorderOn(brightness))),
      child: Column(children: [
        Stack(clipBehavior: Clip.none, children: [
          Icon(feature.icon, size: 40, color: AppTheme.brassOn(brightness)),
          Positioned(right: -4, bottom: -2, child: Icon(Icons.lock_rounded, size: 18, color: AppTheme.brassOn(brightness))),
        ]),
        const SizedBox(height: 12),
        Text(title, textAlign: TextAlign.center, style: AppTheme.sectionStyle),
        const SizedBox(height: 6),
        Text(feature.available ? premiumFeatureDescription(l10n, feature) : l10n.proFeatureOff, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        // ميزة متوقفة ما بتنباع: بلا زر ترقية.
        if (feature.available) ...[
          const SizedBox(height: 16),
          FilledButton(onPressed: () => context.push('/pro'), child: Text(l10n.proLearnMore)),
        ],
      ]),
    );
  }
}

/// يفحص الوصول لميزة قبل تنفيذ فعل (تصدير، فتح شاشة...) بدل غلاف
/// [FeatureGate] حول ودجت كامل — مناسب لأزرار وقوائم منبثقة بسيطة ما
/// بتستاهل شاشة قفل كاملة. لو الوصول مرفوض، بيعرض [LockedFeatureCard]
/// بورقة سفلية وبيرجّع `false`؛ المستدعي يقدر يتحقق قبل ما ينفّذ الفعل.
Future<bool> requireFeature(BuildContext context, WidgetRef ref, PremiumFeature feature) async {
  if (ref.read(featureAccessProvider(feature))) return true;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: LockedFeatureCard(feature: feature),
    ),
  );
  return false;
}
