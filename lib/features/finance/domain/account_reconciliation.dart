import 'finance_models.dart';

/// التصنيف المخصّص لعمليات تسوية الحساب — يميّزها بوضوح عن أي دخل أو
/// مصروف حقيقي بالفلاتر والتقارير، بلا حاجة لنوع عملية جديد.
const reconciliationCategoryId = 'reconciliation';

/// فرق التسوية بين الرصيد المسجَّل والرصيد الفعلي — لا يعدّل أي بيانات،
/// فقط يحسب ماذا يلزم لو المستخدم قرر يسوّي.
class ReconciliationDiff {
  const ReconciliationDiff({required this.accountId, required this.recordedBalance, required this.actualBalance});
  final String accountId;
  final double recordedBalance;
  final double actualBalance;

  double get difference => actualBalance - recordedBalance;
  bool get isBalanced => difference.abs() < 0.01;

  /// نوع العملية التصحيحية المطلوبة لو التسوية صارت: دخل لو الفعلي أكبر
  /// (كان في نقد ما انسجّل)، مصروف لو أصغر (كان في مصروف ما انسجّل).
  FinanceTransactionType? get adjustmentType {
    if (isBalanced) return null;
    return difference > 0 ? FinanceTransactionType.income : FinanceTransactionType.expense;
  }

  double get adjustmentAmount => difference.abs();
}

/// يحسب فرق التسوية لحساب معيّن — دالة نقية، بلا كتابة.
ReconciliationDiff computeReconciliationDiff({required FinanceSnapshot finance, required String accountId, required double actualBalance}) =>
    ReconciliationDiff(accountId: accountId, recordedBalance: finance.balanceFor(accountId), actualBalance: actualBalance);
