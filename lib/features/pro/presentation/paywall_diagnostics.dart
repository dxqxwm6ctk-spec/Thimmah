import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../core/entitlement/entitlement_state.dart';
import '../../../core/entitlement/revenuecat_service.dart';

/// نتيجة فحص إعداد RevenueCat.
class DiagnosticLine {
  const DiagnosticLine(this.ok, this.label, [this.detail]);
  final bool ok;
  final String label;
  final String? detail;
}

/// يقرأ الإعداد الفعلي من RevenueCat ويقارنه بما يتوقّعه الكود.
///
/// سبب وجوده: أكثر عطل شائع بتكامل RevenueCat هو اختلاف حرف واحد بين
/// اسم الـEntitlement باللوحة وما يفحصه الكود. النتيجة إن المستخدم يدفع
/// ويضل مجانياً — بلا أي خطأ ولا سطر بالسجل. هذا الفحص يكشفها بثانية
/// بدل تخمين.
///
/// للتطوير فقط — ما بينعرض للمستخدم.
Future<List<DiagnosticLine>> runPaywallDiagnostics() async {
  final lines = <DiagnosticLine>[];

  // ١) هل الـSDK مهيّأ أصلاً؟
  try {
    final isConfigured = await Purchases.isConfigured;
    lines.add(DiagnosticLine(isConfigured, 'الـSDK مهيّأ',
        isConfigured ? null : 'ما انهيّأ — راجع المفتاح'));
    if (!isConfigured) return lines;
  } catch (error) {
    lines.add(DiagnosticLine(false, 'الـSDK مهيّأ', '$error'));
    return lines;
  }

  // ٢) العروض (Offerings) — لازم يكون في offering افتراضي.
  Offerings? offerings;
  try {
    offerings = await Purchases.getOfferings();
  } catch (error) {
    lines.add(DiagnosticLine(false, 'قراءة العروض', '$error'));
    return lines;
  }

  final current = offerings.current;
  lines.add(DiagnosticLine(current != null, 'في Offering افتراضي',
      current == null
          ? 'ما في — حدّد offering كـCurrent باللوحة'
          : 'المعرّف: ${current.identifier}'));

  if (current == null) return lines;

  // ٣) الباقات: منعرض اللي فعلاً موجود بالـOffering الحالي.
  //
  // ما منقارن بقائمة ثابتة بالكود: المنتجات بتتغيّر باللوحة، والقائمة
  // الثابتة بتعطي [FAIL] لمنتجات شرعية وبتضلّل بدل ما تساعد. الفحص
  // الصحيح هو «شو موجود فعلاً وبأي سعر».
  lines.add(DiagnosticLine(current.availablePackages.isNotEmpty,
      'الباقات متاحة (${current.availablePackages.length})',
      current.availablePackages.isEmpty
          ? 'ما في منتجات — تأكد إنها approved بالمتجر ومربوطة بالـOffering'
          : null));

  for (final package in current.availablePackages) {
    final product = package.storeProduct;
    // السعر من المتجر مباشرة — `priceString` بيجي مُنسّقاً بعملة
    // المستخدم. أي سعر مكتوب بالكود بيصير غلطاً لنص العالم.
    lines.add(DiagnosticLine(true, 'باقة «${package.identifier}»',
        '${product.identifier} — ${product.priceString}'));
  }

  // ٤) الـPaywall — هل **منشور** ومربوط بهذا الـOffering؟
  //
  // ما في طريقة نقرأ الـPaywall من الـSDK مباشرة، فالفحص الحقيقي هو
  // سجل الـSDK وقت العرض. لو التصميم مش منشور أو مربوط بـoffering
  // ثاني، الـSDK **ما بيفشل** — بيعرض قالبه الافتراضي (وردي بالإنجليزي)
  // وبيطبع هذا السطر:
  //   E [Purchases]: Displaying default template because paywall is
  //   missing for offering '<id>'. ... make sure it is published.
  //
  // العطل مضلّل: الشاشة بتنفتح والمنتجات بتبان، فتظن إن كل شي تمام
  // بينما المستخدم بيشوف تصميماً مش تصميمك.
  lines.add(DiagnosticLine(current.availablePackages.isNotEmpty,
      'الـOffering فيه باقات',
      'لو انفتح الـPaywall بتصميم وردي إنجليزي بدل تصميمك: التصميم مش '
      'منشور (Publish) أو مربوط بـoffering غير «${current.identifier}». '
      'راجع سجل الـSDK عن سطر "Displaying default template".'));

  // ٥) الـEntitlement — أهم فحص.
  try {
    final info = await Purchases.getCustomerInfo();
    final allIds = info.entitlements.all.keys.toList();
    final exists = allIds.contains(thimmahEntitlementId);

    if (allIds.isEmpty) {
      // طبيعي قبل أي شراء — ما منقدر نتأكد من الاسم إلا بعد شراء تجريبي.
      lines.add(const DiagnosticLine(true, 'الاستحقاق «thimmah»',
          'ما في استحقاقات فعّالة بعد (طبيعي قبل الشراء). الاسم بينتأكد بعد شراء تجريبي.'));
    } else {
      lines.add(DiagnosticLine(exists, 'الاستحقاق «$thimmahEntitlementId»',
          exists
              ? 'موجود ومطابق'
              : 'الموجود: ${allIds.join('، ')} — الكود بيفحص «$thimmahEntitlementId»'));
    }
  } catch (error) {
    lines.add(DiagnosticLine(false, 'قراءة حالة المشتري', '$error'));
  }

  // ٦) نوع المفتاح.
  final key = RevenueCatKeys.current;
  if (key.isEmpty) {
    lines.add(const DiagnosticLine(false, 'مفتاح إنتاجي',
        'لم يتم تمرير مفتاح RevenueCat للمنصة الحالية'));
    return lines;
  }
  final isTestKey = key.startsWith('test_');
  lines.add(DiagnosticLine(!isTestKey, 'مفتاح إنتاجي',
      isTestKey
          ? 'مفتاح Test Store — بينهار بالإنتاج وبيترفض بمراجعة آبل'
          : 'يبدأ بـ${key.substring(0, 5)}'));

  return lines;
}

/// طباعة النتيجة بالسجل — أسهل طريقة للفحص أثناء التطوير.
Future<void> printPaywallDiagnostics() async {
  final lines = await runPaywallDiagnostics();
  debugPrint('═══ فحص إعداد RevenueCat ═══');
  for (final line in lines) {
    debugPrint('${line.ok ? "[OK]  " : "[FAIL]"} ${line.label}'
        '${line.detail == null ? "" : " — ${line.detail}"}');
  }
}
