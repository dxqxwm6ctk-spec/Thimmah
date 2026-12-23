import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/entitlement/entitlement_controller.dart';
import '../../../core/entitlement/feature_gate.dart';
import '../../../core/settings/settings_controller.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/presentation/finance_controller.dart';
import '../data/captured_payment_store.dart';
import '../data/payment_capture_channel.dart';
import '../domain/captured_payment.dart';
import '../domain/payment_message_parser.dart';

class PaymentCaptureState {
  const PaymentCaptureState({this.pending = const [], this.access = CaptureAccess.unsupported, this.bankApps = false});
  final List<CapturedPayment> pending;
  final CaptureAccess access;
  final bool bankApps;

  PaymentCaptureState copyWith({List<CapturedPayment>? pending, CaptureAccess? access, bool? bankApps}) =>
      PaymentCaptureState(pending: pending ?? this.pending, access: access ?? this.access, bankApps: bankApps ?? this.bankApps);
}

/// هل الالتقاط التلقائي مسموح؟ `null` = لسا منقرأ حالة الاشتراك.
final autoCaptureAllowedProvider = Provider<bool?>((ref) {
  if (ref.watch(featureAccessProvider(PremiumFeature.autoCapture))) return true;
  return ref.watch(entitlementProvider.select((state) => state.isLoading)) ? null : false;
});

final paymentCaptureChannelProvider = Provider<PaymentCaptureChannel>((ref) => PaymentCaptureChannel());

final paymentCaptureControllerProvider = StateNotifierProvider<PaymentCaptureController, PaymentCaptureState>((ref) {
  final controller = PaymentCaptureController(
    store: CapturedPaymentStore(ref.watch(sharedPreferencesProvider)),
    channel: ref.watch(paymentCaptureChannelProvider),
    recordTransaction: ({required amount, required type, required categoryId, required accountId, required date, required note}) =>
        ref.read(financeControllerProvider.notifier).addTransaction(amount: amount, type: type, categoryId: categoryId, accountId: accountId, date: date, note: note),
    markBillPaid: (billId) => ref.read(financeControllerProvider.notifier).toggleBillPaid(billId, markPaid: true),
  );
  ref.listen(autoCaptureAllowedProvider, (_, allowed) => controller.setAutoCapture(allowed), fireImmediately: true);
  return controller;
});

typedef RecordTransaction = Future<String> Function({required double amount, required FinanceTransactionType type, required String categoryId, required String accountId, required DateTime date, required String note});

/// يسحب الرسائل الملتقطة من الطرف الأصلي عند الإقلاع وكل ما رجع التطبيق
/// للمقدّمة، يحلّلها، ويضيف الجديد منها لصندوق المراجعة.
class PaymentCaptureController extends StateNotifier<PaymentCaptureState> with WidgetsBindingObserver {
  PaymentCaptureController({required this.store, required this.channel, required this.recordTransaction, required this.markBillPaid, bool observeLifecycle = true})
    : _observing = observeLifecycle,
      super(PaymentCaptureState(pending: store.loadPending(), bankApps: store.bankApps)) {
    if (_observing) WidgetsBinding.instance.addObserver(this);
    refresh();
  }

  final CapturedPaymentStore store;
  final PaymentCaptureChannel channel;
  final RecordTransaction recordTransaction;
  final Future<void> Function(String billId) markBillPaid;
  final bool _observing;
  Future<void>? _refreshing;

  @override
  // `state` محجوز لحالة StateNotifier نفسها.
  // ignore: avoid_renaming_method_parameters
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) refresh();
  }

  @override
  void dispose() {
    if (_observing) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> refresh() => _refreshing ??= _refresh().whenComplete(() => _refreshing = null);

  bool? _autoCapture;

  /// يفعّل/يوقف الالتقاط حسب الاشتراك. `null` (الحالة لسا بتنقرأ) ما
  /// بيغيّر شي — حتى ما يتوقف الالتقاط عند مشترك دافع كل ما فتح التطبيق.
  Future<void> setAutoCapture(bool? allowed) async {
    if (allowed == null || allowed == _autoCapture) return;
    _autoCapture = allowed;
    await store.setEnabled(allowed);
    if (allowed) {
      // لو في تحديث شغّال من قبل السماح، منستناه وبعدين منسحب الرسائل.
      await _refreshing;
      if (mounted) await refresh();
    }
  }

  Future<void> _refresh() async {
    final access = await channel.access();
    if (!mounted) return;
    state = state.copyWith(access: access);
    // بلا اشتراك ما منسحب ولا منمسح الرسائل المخزّنة بالطرف الأصلي: لو
    // الحالة رجعت مجاني بالغلط (شبكة)، رسائل المشترك بتضل محفوظة.
    if (_autoCapture != true) return;
    final messages = await channel.drain();
    if (!mounted) return;
    if (messages.isNotEmpty) await ingest(messages);
  }

  /// يضيف رسائل للصندوق — مستعمل من الجسر الأصلي ومن «لصق رسالة» يدوياً.
  /// يرجّع عدد العمليات الجديدة اللي انضافت فعلاً.
  Future<int> ingest(List<RawPaymentMessage> messages) async {
    final seen = store.loadSeen();
    final added = <CapturedPayment>[];
    for (final message in messages) {
      final fingerprint = paymentFingerprint(message.text);
      if (seen.contains(fingerprint) || added.any((item) => item.fingerprint == fingerprint)) continue;
      final parsed = parsePaymentMessage(message.text);
      if (parsed == null) continue;
      added.add(CapturedPayment(
        id: newId(),
        fingerprint: fingerprint,
        rawText: message.text.trim(),
        receivedAt: message.receivedAt,
        amount: parsed.amount,
        direction: parsed.direction,
        sender: message.sender,
        currency: parsed.currency,
        merchant: parsed.merchant,
        looksLikeBill: parsed.looksLikeBill,
      ));
    }
    if (added.isEmpty) return 0;
    final pending = [...added, ...state.pending]..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    await store.savePending(pending);
    await store.markSeen(added.map((item) => item.fingerprint));
    if (mounted) state = state.copyWith(pending: pending);
    return added.length;
  }

  /// يسجّل العملية بالمال، ولو اختار المستخدم فاتورة بيعلّمها مدفوعة
  /// (بدون مصروف ثاني من الفاتورة — المصروف هو المبلغ الفعلي من الرسالة).
  Future<void> confirm(CapturedPayment payment, {required double amount, required FinanceTransactionType type, required String accountId, required String categoryId, required String note, String? billId}) async {
    await recordTransaction(amount: amount, type: type, categoryId: categoryId, accountId: accountId, date: payment.receivedAt, note: note);
    if (billId != null) await markBillPaid(billId);
    await _remove(payment.id);
  }

  Future<void> dismiss(CapturedPayment payment) => _remove(payment.id);

  Future<void> _remove(String id) async {
    final pending = state.pending.where((item) => item.id != id).toList();
    await store.savePending(pending);
    if (mounted) state = state.copyWith(pending: pending);
  }

  Future<void> openAccessSettings() => channel.openAccessSettings();

  Future<void> setBankApps(bool value) async {
    await store.setBankApps(value);
    if (mounted) state = state.copyWith(bankApps: value);
  }
}
