import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/features/finance/domain/cash_flow_forecast.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';

void main() {
  group('buildCashFlowForecast', () {
    test('with no bills, subscriptions, or recurring rules, the balance stays flat', () {
      final forecast = buildCashFlowForecast(finance: const FinanceSnapshot(), startBalance: 500, days: 30, from: DateTime(2026, 1, 1));
      expect(forecast.endBalance, 500);
      expect(forecast.netChange, 0);
      expect(forecast.points, hasLength(31)); // يشمل اليوم صفر ويوم 30
    });

    test('an unpaid bill due within the window reduces the projected balance on its due date', () {
      final finance = FinanceSnapshot(bills: [
        Bill(id: 'b1', name: 'كهرباء', amount: 50, dueDate: DateTime(2026, 1, 10), categoryId: 'c', accountId: 'a1'),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 500, days: 30, from: DateTime(2026, 1, 1));
      expect(forecast.endBalance, 450);
      final dayOfBill = forecast.points.firstWhere((p) => p.date == DateTime(2026, 1, 10));
      expect(dayOfBill.projectedBalance, 450);
      final dayBefore = forecast.points.firstWhere((p) => p.date == DateTime(2026, 1, 9));
      expect(dayBefore.projectedBalance, 500);
    });

    test('a paid bill is excluded from the forecast', () {
      final finance = FinanceSnapshot(bills: [
        Bill(id: 'b1', name: 'كهرباء', amount: 50, dueDate: DateTime(2026, 1, 10), categoryId: 'c', accountId: 'a1', paid: true),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 500, days: 30, from: DateTime(2026, 1, 1));
      expect(forecast.endBalance, 500);
    });

    test('a bill due before the forecast window is excluded', () {
      final finance = FinanceSnapshot(bills: [
        Bill(id: 'b1', name: 'قديمة', amount: 50, dueDate: DateTime(2025, 12, 1), categoryId: 'c', accountId: 'a1'),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 500, days: 30, from: DateTime(2026, 1, 1));
      expect(forecast.endBalance, 500);
    });

    test('an active subscription projects forward from its next payment date', () {
      final finance = FinanceSnapshot(subscriptions: [
        Subscription(id: 's1', name: 'نتفلكس', amount: 10, nextPayment: DateTime(2026, 1, 5), categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 100, days: 60, from: DateTime(2026, 1, 1));
      // يومين استحقاق ضمن 60 يوم: 5 يناير و5 فبراير.
      expect(forecast.endBalance, 80);
    });

    test('an inactive subscription is excluded', () {
      final finance = FinanceSnapshot(subscriptions: [
        Subscription(id: 's1', name: 'موقوف', amount: 10, nextPayment: DateTime(2026, 1, 5), categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly, active: false),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 100, days: 30, from: DateTime(2026, 1, 1));
      expect(forecast.endBalance, 100);
    });

    test('an active recurring rule contributes its occurrences within the window', () {
      final finance = FinanceSnapshot(recurringTransactions: [
        RecurringTransaction(id: 'r1', name: 'راتب', amount: 1000, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly, startDate: DateTime(2025, 6, 1)),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 0, days: 40, from: DateTime(2026, 1, 1));
      // ضمن 40 يوم من 1 يناير: 1 يناير و1 فبراير.
      expect(forecast.endBalance, 2000);
    });

    test('expense-type recurring rules reduce the projected balance', () {
      final finance = FinanceSnapshot(recurringTransactions: [
        RecurringTransaction(id: 'r1', name: 'إيجار', amount: 300, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1)),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 1000, days: 30, from: DateTime(2026, 1, 1));
      expect(forecast.endBalance, 700);
    });

    test('combines bills, subscriptions, and recurring rules in the same forecast', () {
      final finance = FinanceSnapshot(
        bills: [Bill(id: 'b1', name: 'كهرباء', amount: 50, dueDate: DateTime(2026, 1, 15), categoryId: 'c', accountId: 'a1')],
        subscriptions: [Subscription(id: 's1', name: 'نتفلكس', amount: 10, nextPayment: DateTime(2026, 1, 5), categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly)],
        recurringTransactions: [RecurringTransaction(id: 'r1', name: 'راتب', amount: 1000, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 1))],
      );
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 0, days: 30, from: DateTime(2026, 1, 1));
      expect(forecast.endBalance, 940); // +1000 -50 -10
    });

    test('firstNegativeDay reports the first date the projected balance dips below zero', () {
      final finance = FinanceSnapshot(bills: [
        Bill(id: 'b1', name: 'كبيرة', amount: 200, dueDate: DateTime(2026, 1, 10), categoryId: 'c', accountId: 'a1'),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 100, days: 30, from: DateTime(2026, 1, 1));
      expect(forecast.firstNegativeDay, DateTime(2026, 1, 10));
    });

    test('firstNegativeDay is null when the balance never goes negative', () {
      final forecast = buildCashFlowForecast(finance: const FinanceSnapshot(), startBalance: 500, days: 30, from: DateTime(2026, 1, 1));
      expect(forecast.firstNegativeDay, isNull);
    });

    test('lowestProjectedBalance finds the minimum across the whole window, not just the end', () {
      final finance = FinanceSnapshot(bills: [
        Bill(id: 'b1', name: 'أول الشهر', amount: 300, dueDate: DateTime(2026, 1, 2), categoryId: 'c', accountId: 'a1'),
        Bill(id: 'b2', name: 'راتب لاحق', amount: 0, dueDate: DateTime(2026, 1, 2), categoryId: 'c', accountId: 'a1', paid: true),
      ], recurringTransactions: [
        RecurringTransaction(id: 'r1', name: 'راتب', amount: 500, type: FinanceTransactionType.income, categoryId: 'c', accountId: 'a1', recurrence: Recurrence.monthly, startDate: DateTime(2026, 1, 25)),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 100, days: 30, from: DateTime(2026, 1, 1));
      // الرصيد ينزل لـ-200 يوم 2، ويرتفع لـ300 يوم 25 — الأدنى -200 مش النهائي.
      expect(forecast.lowestProjectedBalance, -200);
      expect(forecast.endBalance, 300);
    });

    test('events are grouped correctly onto their forecast point', () {
      final finance = FinanceSnapshot(bills: [
        Bill(id: 'b1', name: 'فاتورة', amount: 20, dueDate: DateTime(2026, 1, 5), categoryId: 'c', accountId: 'a1'),
      ]);
      final forecast = buildCashFlowForecast(finance: finance, startBalance: 100, days: 10, from: DateTime(2026, 1, 1));
      final point = forecast.points.firstWhere((p) => p.date == DateTime(2026, 1, 5));
      expect(point.events, hasLength(1));
      expect(point.events.single.source, ForecastSource.bill);
      expect(point.events.single.label, 'فاتورة');
    });

    test('a zero-day forecast still includes the starting point', () {
      final forecast = buildCashFlowForecast(finance: const FinanceSnapshot(), startBalance: 200, days: 0, from: DateTime(2026, 1, 1));
      expect(forecast.points, hasLength(1));
      expect(forecast.endBalance, 200);
    });
  });
}
