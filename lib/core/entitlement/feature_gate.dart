import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
  ),

  /// الوصول من أكثر من جهاز بنفس الحساب.
  multiDevice(
    title: 'تعدّد الأجهزة',
    description: 'نفس بياناتك على الجوال والتابلت',
    icon: Icons.devices_rounded,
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

  /// وسوم وفلاتر متقدمة.
  advancedFilters(
    title: 'الوسوم والفلاتر المتقدمة',
    description: 'صنّف ذممك بوسوم وابحث فيها بدقة',
    icon: Icons.sell_outlined,
  ),

  /// ذمّة مشتركة بين مستخدمين — **مش مبنية بعد** (مرحلة لاحقة).
  sharedThimmah(
    title: 'الذمّة المشتركة',
    description: 'دَين مشترك بينك وبين شخص ثاني، بتشوفوا تعديلاته سوا',
    icon: Icons.group_outlined,
    implemented: false,
  );

  const PremiumFeature({
    required this.title,
    required this.description,
    required this.icon,
    this.implemented = true,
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
}

/// الميزات اللي بتنعرض بالـPaywall: المبنية فقط.
List<PremiumFeature> get advertisablePremiumFeatures =>
    PremiumFeature.values.where((feature) => feature.implemented).toList();

/// هل يقدر المستخدم يوصل لهالميزة؟
///
/// نقطة الفحص الوحيدة بالتطبيق. أي شاشة بدها تعرف إذا ميزة متاحة
/// بتسأل هون، فما بينتشر `isPro` بالواجهات.
///
/// ملاحظة أمنية: هذا فحص واجهة — بيقرر شو بينعرض، مش شو بينحمى.
/// الحماية الحقيقية بقواعد Firestore وبالتحقق من الخادم. مستخدم عدّل
/// التطبيق بيقدر يتجاوز هالفحص، بس ما بيقدر يكتب ولا بايت بالسحابة.
final featureAccessProvider = Provider.family<bool, PremiumFeature>((ref, feature) {
  if (!feature.implemented) return false;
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
    if (compact) {
      return ListTile(
        leading: Icon(feature.icon, color: Colors.grey),
        title: Text(feature.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: const Text('متاحة مع ذمّتي Pro'),
        trailing: const Icon(Icons.lock_outline_rounded, size: 20, color: AppTheme.violet),
        onTap: () => context.push('/pro'),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Icon(feature.icon, size: 40, color: AppTheme.violet),
          const SizedBox(height: 12),
          Text(feature.title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 6),
          Text(feature.description,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => context.push('/pro'),
            style: FilledButton.styleFrom(backgroundColor: AppTheme.navy),
            child: const Text('اعرف عن Pro'),
          ),
        ]),
      ),
    );
  }
}
