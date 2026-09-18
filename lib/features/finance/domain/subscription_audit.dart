import 'finance_models.dart';

/// ملخّص الاشتراكات — يعيد استعمال `monthlyCost`/`yearlyCost` الموجودة
/// أصلاً على `Subscription`، بلا حساب جديد، فقط يجمعها بشكل قابل للعرض.
class SubscriptionAudit {
  const SubscriptionAudit({required this.subscriptions, required this.totalMonthlyCost, required this.totalYearlyCost});

  factory SubscriptionAudit.build(List<Subscription> subscriptions) {
    final active = subscriptions.where((item) => item.active).toList()..sort((a, b) => b.monthlyCost.compareTo(a.monthlyCost));
    return SubscriptionAudit(
      subscriptions: active,
      totalMonthlyCost: active.fold(0, (sum, item) => sum + item.monthlyCost),
      totalYearlyCost: active.fold(0, (sum, item) => sum + item.yearlyCost),
    );
  }

  final List<Subscription> subscriptions;
  final double totalMonthlyCost;
  final double totalYearlyCost;

  /// أكبر [count] اشتراكات كلفةً شهرياً — الأثقل على الميزانية.
  List<Subscription> largest({int count = 3}) => subscriptions.take(count).toList();

  /// نسبة كل اشتراك من إجمالي الكلفة الشهرية — يبيّن أيها يستحوذ على
  /// أكبر جزء من عبء الاشتراكات.
  double shareOf(Subscription subscription) => totalMonthlyCost <= 0 ? 0 : subscription.monthlyCost / totalMonthlyCost;
}
