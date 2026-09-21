import 'finance_models.dart';

/// اسم التصنيف المخصّص لعمليات تسوية الحساب — يميّزها بوضوح عن أي دخل
/// أو مصروف حقيقي بالفلاتر والتقارير، بلا حاجة لنوع عملية جديد.
///
/// **مش معرّف (id) جاهز** — `finance_categories.category_id` عمود
/// `uuid` حقيقي بقيد foreign key نحو `finance_categories.id`
/// (راجع `001_initial_schema.sql`)، فمعرّف نصي ثابت زي `'reconciliation'`
/// كان يرمي مباشرة "invalid input syntax for type uuid" عند أي محاولة
/// تسوية حساب — عطل حقيقي اكتُشف بتجربة حية على حساب Supabase فعلي
/// (محلياً ما كان يظهر، لأن SharedPreferences ما تفرض نوع عمود).
/// الحل: `FinanceController.reconcileAccount` تبحث عن تصنيف بهالاسم
/// بالضبط، وتنشئه مرة وحدة بمعرّف UUID حقيقي (`newId()`) لو ما كان
/// موجوداً — راجع `finance_controller.dart`.
const reconciliationCategoryName = 'تسوية حساب';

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
