import '../../l10n/app_localizations.dart';
import 'audit_entry.dart';

/// يبني جملة السجل المعروضة من الحدث المخزَّن + قيمه، حسب لغة
/// الواجهة الحالية.
///
/// المقابل المعاكس لـ[AuditEntry.event]: الكتابة بتخزّن رمز ثابت،
/// والقراءة بتبني الجملة هون. هيك نفس السطر بيُعرض بالعربي أو
/// الإنجليزي حسب اللغة وقت العرض، لا حسب اللغة وقت كتابته.
/// نوع العملية المخزَّن كرمز (`FinanceTransactionType.name`) → نص
/// بلغة الواجهة. رمز غير معروف بيرجع كما هو بدل ما يفجّر العرض.
String _typeLabel(String code, AppLocalizations l10n) => switch (code) {
      'income' => l10n.txTypeIncome,
      'expense' => l10n.txTypeExpense,
      'transfer' => l10n.txTypeTransfer,
      'debt' => l10n.txTypeDebt,
      'payment' => l10n.txTypePayment,
      _ => code,
    };

String auditSummary(AuditEntry entry, AppLocalizations l10n) {
  String arg(String key) => entry.args[key] ?? '';

  return switch (entry.event) {
    AuditEvent.personCreated => l10n.auditPersonCreated(arg('name')),
    AuditEvent.personRenamed => l10n.auditPersonRenamed(arg('from'), arg('to')),
    AuditEvent.personDeleted => l10n.auditPersonDeleted(arg('name')),
    // الاتجاه نفسه نص واجهة، فبيتخزن كرمز ('owedToMe'/'owedByMe')
    // وبيتترجم هون — لو خزّنّاه مترجم كان رجع نفس العطل الأصلي.
    AuditEvent.debtCreated => l10n.auditDebtCreated(
        arg('name'),
        arg('direction') == 'owedToMe' ? l10n.directionOwedToMe : l10n.directionOwedByMe,
      ),
    AuditEvent.paymentRecorded => l10n.auditPaymentRecorded(arg('name')),
    AuditEvent.debtSettled => l10n.auditDebtSettled(arg('name')),
    AuditEvent.accountCreated => l10n.auditAccountCreated(arg('name')),
    // نوع العملية كمان رمز مخزَّن (`FinanceTransactionType.name`)
    // بيتترجم هون.
    AuditEvent.transactionCreated => l10n.auditTransactionCreated(_typeLabel(arg('type'), l10n), arg('amount')),
    AuditEvent.transactionUpdated => l10n.auditTransactionUpdated(arg('from'), arg('to')),
    AuditEvent.transactionDeleted => l10n.auditTransactionDeleted(arg('amount')),
    AuditEvent.recurringRuleCreated => l10n.auditRecurringCreated(arg('name')),
    AuditEvent.recurringRuleDeleted => l10n.auditRecurringDeleted(arg('name')),
  };
}
