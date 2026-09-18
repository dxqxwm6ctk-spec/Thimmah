import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/subscription_audit.dart';

void main() {
  group('SubscriptionAudit', () {
    final subscriptions = [
      Subscription(id: 's1', name: 'نتفلكس', amount: 10, nextPayment: DateTime(2026, 10), categoryId: 'c', accountId: 'a', recurrence: Recurrence.monthly),
      Subscription(id: 's2', name: 'سبوتيفاي', amount: 60, nextPayment: DateTime(2026, 10), categoryId: 'c', accountId: 'a', recurrence: Recurrence.yearly),
      Subscription(id: 's3', name: 'موقوف', amount: 100, nextPayment: DateTime(2026, 10), categoryId: 'c', accountId: 'a', recurrence: Recurrence.monthly, active: false),
    ];

    test('excludes inactive subscriptions from totals', () {
      final audit = SubscriptionAudit.build(subscriptions);
      expect(audit.subscriptions.map((s) => s.id), isNot(contains('s3')));
    });

    test('totals monthly and yearly cost using each subscription\'s own conversion', () {
      final audit = SubscriptionAudit.build(subscriptions);
      // s1: 10/month. s2: 60/year = 5/month.
      expect(audit.totalMonthlyCost, closeTo(15, 0.01));
      expect(audit.totalYearlyCost, closeTo(180, 0.01));
    });

    test('largest sorts by monthly cost descending', () {
      final audit = SubscriptionAudit.build(subscriptions);
      expect(audit.largest().map((s) => s.id), ['s1', 's2']);
    });

    test('largest respects the requested count', () {
      final audit = SubscriptionAudit.build(subscriptions);
      expect(audit.largest(count: 1).map((s) => s.id), ['s1']);
    });

    test('shareOf reflects each subscription\'s portion of total monthly cost', () {
      final audit = SubscriptionAudit.build(subscriptions);
      final netflix = audit.subscriptions.firstWhere((s) => s.id == 's1');
      expect(audit.shareOf(netflix), closeTo(10 / 15, 0.001));
    });

    test('an empty subscription list produces zero totals without error', () {
      final audit = SubscriptionAudit.build(const []);
      expect(audit.totalMonthlyCost, 0);
      expect(audit.totalYearlyCost, 0);
      expect(audit.largest(), isEmpty);
    });
  });
}
