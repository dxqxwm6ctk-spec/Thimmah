import 'package:flutter_test/flutter_test.dart';
import 'package:thimmah/core/export/pdf_report_builder.dart';
import 'package:thimmah/features/finance/domain/finance_models.dart';
import 'package:thimmah/features/finance/domain/monthly_report.dart';
import 'package:thimmah/features/people/domain/person.dart';

/// اختبارات بنيوية فقط: نتأكد إن المستند يتبنى بلا استثناء وبيرجّع
/// بايتات PDF حقيقية (بادئة %PDF)، مش نتحقق من التنسيق المرئي — هذا
/// خارج نطاق ما يمكن اختباره آلياً بمعقولية.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PdfReportBuilder builder;

  setUpAll(() async {
    builder = await PdfReportBuilder.load();
  });

  bool looksLikePdf(List<int> bytes) => bytes.length > 4 && bytes[0] == 0x25 && bytes[1] == 0x50 && bytes[2] == 0x44 && bytes[3] == 0x46; // %PDF

  group('PdfReportBuilder.buildMonthlyReport', () {
    test('produces valid, non-trivial PDF bytes for an empty month', () async {
      final report = MonthlyReport.build(finance: const FinanceSnapshot(), people: const [], month: DateTime(2026, 1));
      final document = await builder.buildMonthlyReport(const FinanceSnapshot(), report);
      final bytes = await document.save();
      expect(looksLikePdf(bytes), isTrue);
      expect(bytes.length, greaterThan(500));
    });

    test('produces valid PDF bytes for a month with real data', () async {
      final finance = FinanceSnapshot(
        categories: const [FinanceCategory(id: 'c1', name: 'طعام', iconCode: 0, type: FinanceCategoryType.expense)],
        transactions: [
          FinanceTransaction(id: 't1', amount: 100, type: FinanceTransactionType.income, categoryId: 'c1', accountId: 'a1', date: DateTime(2026, 1, 5)),
          FinanceTransaction(id: 't2', amount: 40, type: FinanceTransactionType.expense, categoryId: 'c1', accountId: 'a1', date: DateTime(2026, 1, 10)),
        ],
        budgets: [Budget(id: 'b1', categoryId: 'c1', amount: 50, month: DateTime(2026, 1))],
      );
      final report = MonthlyReport.build(finance: finance, people: const [], month: DateTime(2026, 1));
      final document = await builder.buildMonthlyReport(finance, report);
      final bytes = await document.save();
      expect(looksLikePdf(bytes), isTrue);
    });
  });

  group('PdfReportBuilder.buildDebtStatement', () {
    test('produces valid PDF bytes for an empty people list', () async {
      final document = await builder.buildDebtStatement(const []);
      final bytes = await document.save();
      expect(looksLikePdf(bytes), isTrue);
    });

    test('produces valid PDF bytes including Arabic names and notes', () async {
      final people = [
        Person(id: 'p1', name: 'محمد العتيبي', initials: 'م', colorValue: 0, transactions: [
          DebtTransaction(id: 'd1', note: 'قرض شخصي', amount: 200, date: DateTime(2026, 1, 1), direction: DebtDirection.owedToMe),
        ]),
      ];
      final document = await builder.buildDebtStatement(people);
      final bytes = await document.save();
      expect(looksLikePdf(bytes), isTrue);
      expect(bytes.length, greaterThan(500));
    });
  });

  group('PdfReportBuilder.buildAccountStatement', () {
    test('produces valid PDF bytes for an account with no transactions', () async {
      const account = Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 0);
      final document = await builder.buildAccountStatement(const FinanceSnapshot(), account);
      final bytes = await document.save();
      expect(looksLikePdf(bytes), isTrue);
    });

    test('produces valid PDF bytes with a running balance', () async {
      const account = Account(id: 'a1', name: 'كاش', type: AccountType.cash, currency: 'JOD', openingBalance: 100);
      final finance = FinanceSnapshot(accounts: const [account], transactions: [
        FinanceTransaction(id: 't1', amount: 30, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 1)),
      ]);
      final document = await builder.buildAccountStatement(finance, account);
      final bytes = await document.save();
      expect(looksLikePdf(bytes), isTrue);
    });
  });

  group('PdfReportBuilder.buildTransactionReport', () {
    test('produces valid PDF bytes with no date filter', () async {
      final finance = FinanceSnapshot(transactions: [
        FinanceTransaction(id: 't1', amount: 10, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 1)),
      ]);
      final document = await builder.buildTransactionReport(finance);
      final bytes = await document.save();
      expect(looksLikePdf(bytes), isTrue);
    });

    test('produces valid PDF bytes when a date range is applied', () async {
      final finance = FinanceSnapshot(transactions: [
        FinanceTransaction(id: 't1', amount: 10, type: FinanceTransactionType.expense, categoryId: 'c', accountId: 'a1', date: DateTime(2026, 1, 1)),
      ]);
      final document = await builder.buildTransactionReport(finance, from: DateTime(2026, 1, 1), to: DateTime(2026, 1, 31));
      final bytes = await document.save();
      expect(looksLikePdf(bytes), isTrue);
    });
  });

  test('load() caches the font — repeated calls return quickly without re-reading the asset', () async {
    final first = await PdfReportBuilder.load();
    final second = await PdfReportBuilder.load();
    expect(identical(first, second), isTrue);
  });
}
