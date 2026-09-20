import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/settings/settings_controller.dart';
import '../data/invoice_repository.dart';
import '../domain/invoice.dart';

final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) => InvoiceRepository(ref.watch(sharedPreferencesProvider)));

final invoiceControllerProvider = StateNotifierProvider<InvoiceController, AsyncValue<List<Invoice>>>(
  (ref) => InvoiceController(ref.watch(invoiceRepositoryProvider)),
);

class InvoiceController extends StateNotifier<AsyncValue<List<Invoice>>> {
  InvoiceController(this.repository) : super(const AsyncLoading()) {
    load();
  }
  final InvoiceRepository repository;

  Future<void> load() async {
    try {
      final invoices = await repository.load();
      state = AsyncData(invoices);
    } catch (error, stack) {
      state = AsyncError(error, stack);
    }
  }

  List<Invoice> get _invoices => state.valueOrNull ?? const [];

  Future<Invoice> createInvoice({
    required String customerId,
    required String invoiceNumber,
    required DateTime dueDate,
    required List<InvoiceLineItem> lineItems,
    required InvoiceStatus status,
    bool reminderEnabled = false,
  }) async {
    if (lineItems.isEmpty) throw const FormatException('أضف بنداً واحداً على الأقل');
    if (lineItems.any((item) => item.quantity <= 0 || item.unitPrice < 0)) {
      throw const FormatException('تحقّق من الكمية والسعر بكل بند');
    }
    final invoice = Invoice(
      id: newId(),
      customerId: customerId,
      invoiceNumber: invoiceNumber,
      issuedAt: DateTime.now(),
      dueDate: dueDate,
      lineItems: lineItems,
      status: status,
      reminderEnabled: reminderEnabled,
    );
    await repository.upsert(invoice);
    state = AsyncData([invoice, ..._invoices]);
    return invoice;
  }

  List<Invoice> forCustomer(String customerId) => _invoices.where((item) => item.customerId == customerId).toList();

  /// يسجّل دفعة مقابل فاتورة محدّدة، ويحدّث حالتها لـ`paid` لو غطّت
  /// الدفعات كامل المستحق (شامل الضريبة الحالية للمنشأة).
  Future<void> collectPayment({required String invoiceId, required double amount, required DateTime collectedAt, String note = '', required double companyTaxRate}) async {
    if (amount <= 0) throw const FormatException('المبلغ يجب أن يكون أكبر من صفر');
    final index = _invoices.indexWhere((item) => item.id == invoiceId);
    if (index < 0) throw const FormatException('الفاتورة غير موجودة');
    final invoice = _invoices[index];
    final payment = PaymentRecord(id: newId(), amount: amount, collectedAt: collectedAt, note: note.trim());
    final updatedPayments = [...invoice.payments, payment];
    final paidTotal = updatedPayments.fold(0.0, (sum, item) => sum + item.amount);
    final fullySettled = paidTotal >= invoice.total(companyTaxRate) - 0.01;
    final updated = invoice.copyWith(payments: updatedPayments, status: fullySettled ? InvoiceStatus.paid : invoice.status, paidAt: fullySettled ? collectedAt : null, clearPaidAt: !fullySettled);
    await repository.upsert(updated);
    final list = [..._invoices]..[index] = updated;
    state = AsyncData(list);
  }

  /// يسجّل دفعة على أقدم فاتورة مفتوحة لعميل معيّن — الاستخدام
  /// المبسّط من شاشة تفاصيل العميل حين لا يختار المستخدم فاتورة بعينها.
  Future<void> collectPaymentForOldestOpenInvoice({required String customerId, required double amount, required DateTime collectedAt, String note = '', required double companyTaxRate}) async {
    final open = forCustomer(customerId).where((item) => item.status == InvoiceStatus.open).toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    if (open.isEmpty) throw const FormatException('لا توجد فاتورة مفتوحة لهذا العميل');
    await collectPayment(invoiceId: open.first.id, amount: amount, collectedAt: collectedAt, note: note, companyTaxRate: companyTaxRate);
  }
}
