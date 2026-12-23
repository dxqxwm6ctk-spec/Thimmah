import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart' show ProductDetails;

import 'entitlement_controller.dart';

/// خطة اشتراك جاهزة للعرض. السعر نص جاهز من المتجر بعملة المستخدم —
/// ما في أي سعر مكتوب بالكود.
class ProPlan {
  const ProPlan({required this.id, required this.isYearly, required this.price, required this.priceString, required this.currencyCode, this.pricePerMonthString, this.trialDays, this.product});

  final String id;
  final bool isYearly;
  final double price;
  final String priceString;
  final String currencyCode;
  final String? pricePerMonthString;

  /// أيام التجربة المجانية **لهالمستخدم تحديداً**، أو null لو ما بيستحقها
  /// (استعملها قبل) — ما منعد بتجربة مجانية والمتجر رح يخصم فوراً.
  final int? trialDays;

  /// null بالاختبارات بس.
  final ProductDetails? product;
}

/// نسبة التوفير بالسنوي مقابل 12 شهر، أو null لو ما بتنحسب.
int? yearlySavingsPercent(List<ProPlan> plans) {
  final yearly = plans.where((plan) => plan.isYearly).firstOrNull;
  final monthly = plans.where((plan) => !plan.isYearly).firstOrNull;
  if (yearly == null || monthly == null || monthly.price <= 0 || yearly.currencyCode != monthly.currencyCode) return null;
  final percent = ((1 - yearly.price / (monthly.price * 12)) * 100).floor();
  return percent > 0 ? percent : null;
}

/// الخطط من المتجر، السنوية أولاً. قائمة فاضية = المتجر مش جاهز.
final proPlansProvider = FutureProvider.autoDispose<List<ProPlan>>((ref) => ref.watch(storeServiceProvider).plans());
