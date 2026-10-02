import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../shared/widgets/app_page.dart' show formatMoney;
import '../../finance/domain/finance_models.dart';
import '../../finance/presentation/finance_controller.dart';
import '../../people/presentation/people_controller.dart' show reminderServiceProvider;
import '../data/rent_repository.dart';
import '../domain/rent_models.dart';
import '../domain/shared_rent.dart';

/// اسم تصنيف دخل الإيجار عند المؤجّر، ومصروفه عند المستأجر — نفس
/// التسميات بالتصميم (T7 «الفئة: إيجارات»، V2 «فئة سكن»).
const rentIncomeCategoryName = 'إيجارات';
const rentExpenseCategoryName = 'سكن';

final rentRepositoryProvider = Provider<RentRepository>((ref) => RentRepository(ref.watch(sharedPreferencesProvider)));

final rentControllerProvider = StateNotifierProvider<RentController, AsyncValue<List<RentContract>>>(
  (ref) => RentController(ref, ref.watch(rentRepositoryProvider), ref.watch(reminderServiceProvider)),
);

/// ربط سريع حركة «المال» ← دفعة إيجار — شاشة المال تستعمله لتوسم
/// الحركة بـ«إيجار · ت1» وتفتح العقد عند النقر (T11).
final rentPaymentByTransactionProvider = Provider<Map<String, ({RentContract contract, RentPayment payment})>>((ref) {
  final contracts = ref.watch(rentControllerProvider).valueOrNull ?? const [];
  return {
    for (final contract in contracts)
      for (final payment in contract.payments)
        if (payment.transactionId != null) payment.transactionId!: (contract: contract, payment: payment),
  };
});

class RentController extends StateNotifier<AsyncValue<List<RentContract>>> {
  RentController(this._ref, this.repository, this.reminderService) : super(const AsyncLoading()) {
    load();
  }

  final Ref _ref;
  final RentRepository repository;
  final ReminderService reminderService;

  List<RentContract> get contracts => state.valueOrNull ?? const [];

  RentContract? byId(String id) => contracts.where((item) => item.id == id).firstOrNull;
  RentContract? bySharedId(String sharedId) => contracts.where((item) => item.sharedContractId == sharedId).firstOrNull;

  Future<void> load() async {
    try {
      final loaded = await repository.load();
      if (!mounted) return;
      state = AsyncData(loaded);
    } catch (error, stack) {
      if (mounted) state = AsyncError(error, stack);
    }
  }

  Future<void> _save(List<RentContract> next) async {
    await repository.saveAll(next);
    if (mounted) state = AsyncData(next);
  }

  Future<void> _replace(RentContract contract) async {
    final next = [for (final item in contracts) item.id == contract.id ? contract : item];
    await _save(next);
    await _syncReminders(contract);
  }

  RentContract _require(String id) {
    final contract = byId(id);
    if (contract == null) throw const FormatException('العقد غير موجود');
    return contract;
  }

  // ── إنشاء وتعديل ────────────────────────────────────────────────

  Future<RentContract> createContract({
    required RentRole role,
    required String propertyName,
    required PropertyType propertyType,
    required String counterpartyName,
    required double monthlyRent,
    required DateTime startDate,
    required DateTime endDate,
    required int dueDay,
    String address = '',
    String unit = '',
    String? photoPath,
    String counterpartyPhone = '',
    double deposit = 0,
    bool variableRent = false,
    String? contractFilePath,
    String? sharedContractId,
  }) async {
    if (propertyName.trim().isEmpty) throw const FormatException('اكتب اسم العقار');
    if (monthlyRent <= 0) throw const FormatException('أدخل قيمة إيجار أكبر من صفر');
    if (!endDate.isAfter(startDate)) throw const FormatException('نهاية العقد يجب أن تكون بعد بدايته');
    if (monthsBetween(startDate, endDate) > 120) throw const FormatException('مدة العقد أطول من 10 سنوات');
    final contract = RentContract(
      id: newId(),
      role: role,
      propertyName: propertyName.trim(),
      propertyType: propertyType,
      address: address.trim(),
      unit: unit.trim(),
      photoPath: photoPath,
      counterpartyName: counterpartyName.trim(),
      counterpartyPhone: counterpartyPhone.trim(),
      monthlyRent: monthlyRent,
      startDate: startDate,
      endDate: endDate,
      dueDay: dueDay,
      deposit: deposit,
      variableRent: variableRent,
      contractFilePath: contractFilePath,
      sharedContractId: sharedContractId,
      payments: generateRentSchedule(start: startDate, end: endDate, dueDay: dueDay, amount: monthlyRent, newId: newId),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _save([...contracts, contract]);
    await _syncReminders(contract);
    return contract;
  }

  /// تعديل شروط العقد — الدفعات المسجّلة تبقى، وغير المسجّلة تتولّد
  /// من جديد بالقيمة والمواعيد الجديدة.
  Future<void> updateContract(RentContract contract) async {
    if (contract.propertyName.trim().isEmpty) throw const FormatException('اكتب اسم العقار');
    if (contract.monthlyRent <= 0) throw const FormatException('أدخل قيمة إيجار أكبر من صفر');
    if (!contract.endDate.isAfter(contract.startDate)) throw const FormatException('نهاية العقد يجب أن تكون بعد بدايته');
    final payments = generateRentSchedule(start: contract.startDate, end: contract.endDate, dueDay: contract.dueDay, amount: contract.monthlyRent, newId: newId, existing: contract.payments);
    // الدفعات المسجّلة خارج المدة الجديدة ما بتنمحي — سجل مالي حقيقي.
    final orphanPaid = contract.payments.where((item) => item.isSettledLocally && !payments.any((next) => next.id == item.id));
    await _replace(contract.copyWith(payments: [...payments, ...orphanPaid]));
  }

  Future<void> deleteContract(String id) async {
    await _cancelReminders(id);
    await _save(contracts.where((item) => item.id != id).toList());
  }

  Future<void> updateReminders(String contractId, RentReminderSettings reminders) async => _replace(_require(contractId).copyWith(reminders: reminders));

  Future<void> setAccount(String contractId, String accountId) async => _replace(_require(contractId).copyWith(accountId: accountId));

  // ── الدفعات ─────────────────────────────────────────────────────

  /// يسجّل دفعة: حركة بـ«المال» (دخل للمؤجّر، مصروف للمستأجر) + رقم
  /// إيصال. [awaitingConfirmation] للمستأجر بعقد مشترك: المصروف
  /// يُسجَّل الآن، والدفعة تبقى "بانتظار التأكيد" حتى يؤكّد المؤجّر.
  Future<RentPayment> markPaid({
    required String contractId,
    required String paymentId,
    required double amount,
    required DateTime paidAt,
    required RentPaymentMethod method,
    String reference = '',
    String? accountId,
    bool awaitingConfirmation = false,
    String? sharedPaymentId,
    String? receiptNumber,
  }) async {
    if (amount <= 0) throw const FormatException('أدخل مبلغاً أكبر من صفر');
    final contract = _require(contractId);
    final payment = contract.payments.where((item) => item.id == paymentId).firstOrNull;
    if (payment == null) throw const FormatException('الدفعة غير موجودة');
    if (payment.isSettledLocally) return payment;
    final transactionId = await _recordTransaction(contract, amount: amount, date: paidAt, period: payment.period, accountId: accountId);
    final updated = payment.copyWith(
      paidAmount: amount,
      paidAt: paidAt,
      method: method,
      reference: reference.trim(),
      transactionId: transactionId,
      receiptNumber: receiptNumber ?? await repository.nextReceiptNumber(paidAt),
      awaitingConfirmation: awaitingConfirmation,
      sharedPaymentId: sharedPaymentId,
    );
    // `_require` من جديد: `_recordTransaction` ممكن ياخد وقت، ونسخة
    // العقد لازم تكون الأحدث قبل الكتابة.
    final fresh = _require(contractId);
    await _replace(fresh.copyWith(accountId: accountId ?? fresh.accountId, payments: [for (final item in fresh.payments) item.id == paymentId ? updated : item]));
    return updated;
  }

  /// المؤجّر أكّد دفعة أبلغ بها المستأجر — الحركة موجودة أصلاً، بس
  /// الحالة تتحوّل لـ"مدفوع".
  Future<void> confirmReported(String contractId, String paymentId, {String? receiptNumber}) async {
    final contract = _require(contractId);
    await _replace(contract.copyWith(payments: [
      for (final item in contract.payments) item.id == paymentId ? item.copyWith(awaitingConfirmation: false, receiptNumber: receiptNumber ?? item.receiptNumber) : item,
    ]));
  }

  /// إلغاء تسجيل الدفعة — يحذف حركتها من «المال» أيضاً حتى ما يبقى
  /// دخل/مصروف يتيم.
  Future<void> revertPayment(String contractId, String paymentId) async {
    final contract = _require(contractId);
    final payment = contract.payments.where((item) => item.id == paymentId).firstOrNull;
    if (payment == null) return;
    final transactionId = payment.transactionId;
    if (transactionId != null) {
      final finance = _ref.read(financeControllerProvider).valueOrNull;
      if (finance?.transactions.any((item) => item.id == transactionId) ?? false) {
        await _ref.read(financeControllerProvider.notifier).deleteTransaction(transactionId);
      }
    }
    final fresh = _require(contractId);
    await _replace(fresh.copyWith(payments: [for (final item in fresh.payments) item.id == paymentId ? item.copyWith(clearPaid: true) : item]));
  }

  /// تأجيل موعد دفعة (طلب تأجيل مقبول، V5) — التذكيرات تتحرّك معها.
  Future<void> postponePayment(String contractId, DateTime period, DateTime newDueDate) async {
    final contract = _require(contractId);
    final payment = contract.paymentFor(period);
    if (payment == null || payment.isSettledLocally) return;
    if (_sameDay(payment.dueDate, newDueDate)) return;
    await _replace(contract.copyWith(payments: [for (final item in contract.payments) item.id == payment.id ? item.copyWith(dueDate: newDueDate) : item]));
  }

  /// تجديد العقد (V7) — يمدّ الجدول بدفعات جديدة بالقيمة الجديدة.
  Future<void> applyRenewal(String contractId, {required double rent, required DateTime start, required int months, double? deposit}) async {
    final contract = _require(contractId);
    final newEnd = DateTime(start.year, start.month + months, 0);
    if (!newEnd.isAfter(contract.endDate)) return;
    final extension = generateRentSchedule(start: DateTime(start.year, start.month), end: newEnd, dueDay: contract.dueDay, amount: rent, newId: newId, existing: contract.payments);
    final kept = contract.payments.where((item) => !extension.any((next) => next.id == item.id));
    await _replace(contract.copyWith(monthlyRent: rent, endDate: newEnd, deposit: deposit ?? contract.deposit, payments: [...kept, ...extension]));
  }

  /// تسوية التأمين (V8): عند المستأجر المُعاد يُسجَّل دخلاً، وعند
  /// الطرفين ينتهي العقد.
  Future<void> settleDeposit(String contractId, double refund) async {
    final contract = _require(contractId);
    if (contract.depositSettled) return;
    if (!contract.isLandlord && refund > 0) {
      final accountId = _defaultAccountId(contract, null);
      final categoryId = await _ref.read(financeControllerProvider.notifier).ensureCategoryId(name: rentIncomeCategoryName, type: FinanceCategoryType.income, iconCode: 0xe88a);
      await _ref.read(financeControllerProvider.notifier).addTransaction(amount: refund, type: FinanceTransactionType.income, categoryId: categoryId, accountId: accountId, date: DateTime.now(), note: 'استرداد تأمين ${contract.propertyName}');
    }
    await _replace(_require(contractId).copyWith(depositSettled: true, ended: true));
    await _cancelReminders(contractId);
  }

  Future<void> linkShared(String contractId, String? sharedContractId) async {
    final contract = _require(contractId);
    await _replace(sharedContractId == null ? contract.copyWith(clearSharedContract: true) : contract.copyWith(sharedContractId: sharedContractId));
  }

  /// المستأجر قبل دعوة (V2) — ننشئ نسخته المحلية من شروط الخادم.
  Future<RentContract> importSharedAsTenant(SharedRentContract shared) async {
    final existing = bySharedId(shared.id);
    if (existing != null) return existing;
    return createContract(
      role: RentRole.tenant,
      propertyName: shared.propertyName,
      propertyType: PropertyType.values.where((item) => item.name == shared.propertyType).firstOrNull ?? PropertyType.apartment,
      counterpartyName: shared.landlordName,
      monthlyRent: shared.monthlyRent,
      startDate: shared.startDate,
      endDate: shared.endDate,
      dueDay: shared.dueDay,
      unit: shared.unit,
      deposit: shared.deposit,
      sharedContractId: shared.id,
    );
  }

  // ── داخلي ───────────────────────────────────────────────────────

  String _defaultAccountId(RentContract contract, String? accountId) {
    final accounts = _ref.read(financeControllerProvider).valueOrNull?.accounts.where((item) => item.active).toList() ?? const <Account>[];
    if (accounts.isEmpty) throw const FormatException('أضف حساباً في «المال» أولاً حتى تُسجَّل الدفعة');
    for (final candidate in [accountId, contract.accountId]) {
      if (candidate != null && accounts.any((item) => item.id == candidate)) return candidate;
    }
    return accounts.first.id;
  }

  Future<String> _recordTransaction(RentContract contract, {required double amount, required DateTime date, required DateTime period, String? accountId}) async {
    final finance = _ref.read(financeControllerProvider.notifier);
    final resolvedAccount = _defaultAccountId(contract, accountId);
    final categoryId = contract.isLandlord
        ? await finance.ensureCategoryId(name: rentIncomeCategoryName, type: FinanceCategoryType.income, iconCode: 0xe88a)
        : await finance.ensureCategoryId(name: rentExpenseCategoryName, type: FinanceCategoryType.expense, iconCode: 0xe318);
    return finance.addTransaction(
      amount: amount,
      type: contract.isLandlord ? FinanceTransactionType.income : FinanceTransactionType.expense,
      categoryId: categoryId,
      accountId: resolvedAccount,
      date: date,
      note: 'إيجار ${contract.propertyName}',
    );
  }

  static const _reminderKinds = ['before', 'due', 'late1', 'late2', 'late3', 'expiry'];

  Future<void> _cancelReminders(String contractId) async {
    for (final kind in _reminderKinds) {
      await reminderService.cancel('rent:$contractId:$kind');
    }
  }

  /// يعيد جدولة تذكيرات العقد حسب أول دفعة غير مسجّلة (T9) — آمن
  /// للاستدعاء بعد أي تعديل، يلغي القديم أولاً.
  Future<void> _syncReminders(RentContract contract) async {
    try {
      await _cancelReminders(contract.id);
      if (contract.ended) return;
      final settings = contract.reminders;
      final next = contract.nextUnpaid();
      final title = contract.isLandlord ? 'إيجار ${contract.propertyName}' : 'إيجارك: ${contract.propertyName}';
      if (next != null) {
        final due = DateTime(next.dueDate.year, next.dueDate.month, next.dueDate.day, 9);
        final amount = formatMoney(next.amount);
        if (settings.beforeEnabled) {
          await reminderService.schedule(id: 'rent:${contract.id}:before', title: title, body: 'إيجار ${contract.propertyName} ($amount) يستحق بعد ${settings.beforeDays} ${settings.beforeDays <= 10 ? 'أيام' : 'يوماً'}.', at: due.subtract(Duration(days: settings.beforeDays)));
        }
        if (settings.dueDayEnabled) {
          await reminderService.schedule(id: 'rent:${contract.id}:due', title: title, body: 'إيجار ${contract.propertyName} ($amount) يستحق اليوم.', at: due);
        }
        if (settings.lateEnabled) {
          // بعد يوم من الموعد، ثم كل 3 أيام — ثلاث مرات كحد أقصى لحد
          // ما يُسجَّل الدفع (كل تسجيل/فتح يعيد الجدولة من جديد).
          for (final (index, offset) in const [1, 4, 7].indexed) {
            await reminderService.schedule(id: 'rent:${contract.id}:late${index + 1}', title: title, body: 'إيجار ${contract.propertyName} ($amount) متأخر $offset ${offset == 1 ? 'يوم' : 'أيام'}.', at: due.add(Duration(days: offset)));
          }
        }
      }
      if (settings.expiryEnabled) {
        final end = DateTime(contract.endDate.year, contract.endDate.month, contract.endDate.day, 9);
        await reminderService.schedule(id: 'rent:${contract.id}:expiry', title: title, body: 'عقد ${contract.propertyName} ينتهي بعد ${settings.expiryDays} يوماً.', at: end.subtract(Duration(days: settings.expiryDays)));
      }
    } catch (error, stackTrace) {
      reportSyncFailure('RentController._syncReminders', error, stackTrace);
    }
}
}

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
