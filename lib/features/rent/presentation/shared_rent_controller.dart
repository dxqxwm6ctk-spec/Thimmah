import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../core/supabase/supabase_client.dart';
import '../data/supabase_shared_rent_repository.dart';
import '../domain/rent_models.dart';
import '../domain/shared_rent.dart';
import 'rent_controller.dart';

/// المشاركة تتطلّب تسجيل الدخول لدى الطرفين + Supabase جاهز — نفس شرط
/// `sharedDebtAvailableProvider`. العقود المحلية تشتغل بدونها تماماً.
final sharedRentAvailableProvider = Provider<bool>((ref) {
  final auth = ref.watch(authControllerProvider);
  final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;
  return auth.status == AuthStatus.authenticated && cloudReady;
});

final sharedRentRepositoryProvider = Provider<SupabaseSharedRentRepository?>((ref) {
  if (!ref.watch(sharedRentAvailableProvider)) return null;
  return SupabaseSharedRentRepository(ref.watch(authControllerProvider).user!.uid);
});

class SharedRentState {
  const SharedRentState({this.uid, this.contracts = const [], this.paymentsByContract = const {}, this.requestsByContract = const {}});
  final String? uid;
  final List<SharedRentContract> contracts;
  final Map<String, List<SharedRentPayment>> paymentsByContract;
  final Map<String, List<RentRequest>> requestsByContract;

  SharedRentContract? contract(String? id) => id == null ? null : contracts.where((item) => item.id == id).firstOrNull;
  List<SharedRentPayment> payments(String? id) => paymentsByContract[id] ?? const [];
  List<RentRequest> requests(String? id) => requestsByContract[id] ?? const [];

  /// دفعات أبلغ بها المستأجر وتنتظر تأكيد المؤجّر (V3).
  List<SharedRentPayment> pendingConfirmations(String? id) => payments(id).where((item) => item.status == SharedRentPaymentStatus.reported).toList();

  /// طلبات مفتوحة تنتظر ردّ المستخدم الحالي تحديداً.
  List<RentRequest> awaitingMyResponse(String? id) => requests(id).where((item) => item.isOpen && item.createdBy != uid).toList();
}

final sharedRentControllerProvider = StateNotifierProvider<SharedRentController, AsyncValue<SharedRentState>>((ref) {
  final auth = ref.watch(authControllerProvider);
  final controller = SharedRentController(ref, ref.watch(sharedRentRepositoryProvider), auth.user?.uid, auth.user?.displayName ?? '');
  // push من الطرف الآخر والتطبيق مفتوح — نحدّث فوراً بلا انتظار نقرة
  // على الإشعار أو سحب للتحديث (راجع supabase/functions/shared-rent-notify).
  final subscription = ref.read(pushNotificationServiceProvider).onForegroundData.where((data) => data['type'] == 'shared_rent').listen((_) => controller.load());
  ref.onDispose(subscription.cancel);
  return controller;
});

class SharedRentController extends StateNotifier<AsyncValue<SharedRentState>> {
  SharedRentController(this._ref, this.repository, this.uid, this.displayName) : super(const AsyncLoading()) {
    load();
  }

  final Ref _ref;
  final SupabaseSharedRentRepository? repository;
  final String? uid;
  final String displayName;
  int _generation = 0;

  RentController get _rent => _ref.read(rentControllerProvider.notifier);
  SharedRentState get _state => state.valueOrNull ?? SharedRentState(uid: uid);

  Future<void> load() async {
    final repo = repository;
    if (repo == null) {
      if (mounted) state = AsyncData(SharedRentState(uid: uid));
      return;
    }
    final generation = ++_generation;
    try {
      final contracts = await repo.loadContracts();
      final payments = <String, List<SharedRentPayment>>{};
      final requests = <String, List<RentRequest>>{};
      for (final contract in contracts) {
        payments[contract.id] = await repo.loadPayments(contract.id);
        requests[contract.id] = await repo.loadRequests(contract.id);
      }
      if (!mounted || generation != _generation) return;
      final next = SharedRentState(uid: uid, contracts: contracts, paymentsByContract: payments, requestsByContract: requests);
      state = AsyncData(next);
      await _syncLocal(next);
    } catch (error, stackTrace) {
      if (!mounted || generation != _generation) return;
      reportSyncFailure('SharedRentController.load', error, stackTrace);
      state = AsyncError(error, stackTrace);
    }
  }

  SupabaseSharedRentRepository _repo() {
    final repo = repository;
    if (repo == null) throw const FormatException('المشاركة تحتاج تسجيل الدخول ومزامنة سحابية فعّالة');
    return repo;
  }

  bool isLandlordOf(SharedRentContract contract) => contract.landlordUserId == uid;

  // ── الدعوة (V1، V2) ─────────────────────────────────────────────

  Future<SharedRentContract> shareContract(RentContract local, {required bool shareReceipts, required bool shareContractFile}) async {
    if (!local.isLandlord) throw const FormatException('المشاركة يبدأها المؤجّر');
    final repo = _repo();
    final existing = _state.contract(local.sharedContractId);
    if (existing != null && existing.status != SharedRentStatus.pending) return existing;
    final shared = await repo.createInvite(
      existingId: existing?.id,
      landlordName: displayName,
      tenantName: local.counterpartyName,
      propertyName: local.propertyName,
      propertyType: local.propertyType.name,
      unit: local.unit,
      monthlyRent: local.monthlyRent,
      startDate: local.startDate,
      endDate: local.endDate,
      dueDay: local.dueDay.clamp(1, 28),
      deposit: local.deposit,
      shareReceipts: shareReceipts,
      shareContractFile: shareContractFile,
    );
    final filePath = local.contractFilePath;
    if (shareContractFile && filePath != null && File(filePath).existsSync()) {
      try {
        final remote = await repo.uploadFile(shared.id, File(filePath));
        await repo.updateContract(shared.id, {'contract_file_path': remote});
      } catch (_) {
        // ملف العقد اختياري — فشل رفعه ما لازم يلغي الدعوة نفسها.
      }
    }
    await _rent.linkShared(local.id, shared.id);
    await load();
    return _state.contract(shared.id) ?? shared;
  }

  Future<RentInvitePreview?> previewInvite(String code) => _repo().previewInvite(code);

  Future<RentContract?> acceptInvite(String code) async {
    final contractId = await _repo().acceptInvite(code, displayName);
    await load();
    return _rent.bySharedId(contractId);
  }

  Future<void> flagInvite(String code, String note) => _repo().flagInvite(code, note);

  Future<void> updatePermissions(String sharedId, {bool? allowPaymentReports, bool? allowRequests, bool? autoSendReceipt, bool? shareReceipts, bool? shareContractFile}) async {
    await _repo().updateContract(sharedId, {
      'allow_payment_reports': ?allowPaymentReports,
      'allow_requests': ?allowRequests,
      'auto_send_receipt': ?autoSendReceipt,
      'share_receipts': ?shareReceipts,
      'share_contract_file': ?shareContractFile,
    });
    await load();
  }

  /// إيقاف المشاركة (V9) — العقد يبقى عند المؤجّر كما هو، والمستأجر
  /// يحتفظ بنسخته وإيصالاته. لا شيء يُحذف.
  Future<void> stopSharing(RentContract local) async {
    final sharedId = local.sharedContractId;
    if (sharedId == null) return;
    final shared = _state.contract(sharedId);
    if (shared != null && isLandlordOf(shared)) {
      await _repo().updateContract(sharedId, {'status': 'stopped', 'invite_code': null, 'invite_expires_at': null});
    } else if (shared != null) {
      await _repo().leaveContract(sharedId);
    }
    await _rent.linkShared(local.id, null);
    await load();
  }

  // ── الدفعات (V3، V4) ────────────────────────────────────────────

  /// المستأجر يُبلغ بالدفع: المصروف يُسجَّل عنده الآن كـ"بانتظار
  /// التأكيد"، والإثبات يُرفع لمجلد العقد.
  Future<void> reportPayment({required RentContract local, required RentPayment payment, required double amount, required DateTime paidAt, required RentPaymentMethod method, String reference = '', File? proof, String? accountId}) async {
    final sharedId = local.sharedContractId;
    if (sharedId == null) throw const FormatException('العقد غير مرتبط');
    final repo = _repo();
    final proofPath = proof == null ? null : await repo.uploadFile(sharedId, proof);
    final remote = await repo.addPayment(contractId: sharedId, period: payment.period, amount: amount, method: method.name, reference: reference, confirmed: false, idempotencyKey: payment.id, paidAt: paidAt, proofPath: proofPath);
    await _rent.markPaid(contractId: local.id, paymentId: payment.id, amount: amount, paidAt: paidAt, method: method, reference: reference, accountId: accountId, awaitingConfirmation: true, sharedPaymentId: remote.id);
    await load();
  }

  /// المؤجّر سجّل دفعة بنفسه على عقد مرتبط — تنعكس عند المستأجر
  /// كمؤكّدة (ويصله الإيصال لو الإيصالات مشتركة).
  Future<void> pushLandlordPayment(RentContract local, RentPayment payment) async {
    final sharedId = local.sharedContractId;
    final repo = repository;
    if (sharedId == null || repo == null || payment.paidAt == null) return;
    final shared = _state.contract(sharedId);
    if (shared == null || shared.status != SharedRentStatus.active) return;
    try {
      await repo.addPayment(contractId: sharedId, period: payment.period, amount: payment.paidAmount ?? payment.amount, method: (payment.method ?? RentPaymentMethod.cash).name, reference: payment.reference, confirmed: true, idempotencyKey: payment.id, paidAt: payment.paidAt, receiptNumber: payment.receiptNumber);
      await load();
    } catch (_) {
      // الدفعة محفوظة محلياً ومسجّلة بـ«المال» — فشل نشرها للمستأجر
      // يتسجّل داخل المستودع (reportSyncFailure) بلا ما يُفشل تسجيل
      // الدفع نفسه عند المؤجّر.
    }
  }

  Future<void> confirmPayment(RentContract local, SharedRentPayment remote, {String? accountId}) async {
    final payment = local.paymentFor(remote.period);
    String? receipt;
    if (payment != null && !payment.isSettledLocally) {
      final saved = await _rent.markPaid(contractId: local.id, paymentId: payment.id, amount: remote.amount, paidAt: remote.paidAt ?? DateTime.now(), method: _method(remote.method), reference: remote.reference, accountId: accountId, sharedPaymentId: remote.id);
      receipt = saved.receiptNumber;
    } else {
      receipt = payment?.receiptNumber;
    }
    await _repo().setPaymentStatus(remote.id, SharedRentPaymentStatus.confirmed, receiptNumber: receipt);
    await load();
  }

  Future<void> rejectPayment(SharedRentPayment remote) async {
    await _repo().setPaymentStatus(remote.id, SharedRentPaymentStatus.rejected);
    await load();
  }

  Future<String> fileUrl(String path) => _repo().signedUrl(path);

  // ── الطلبات (V5، V6) ────────────────────────────────────────────

  Future<void> createRequest({required RentContract local, required RentRequestKind kind, String description = '', RentRequestPriority priority = RentRequestPriority.normal, Map<String, dynamic> payload = const {}, List<File> photos = const []}) async {
    final sharedId = local.sharedContractId;
    if (sharedId == null) throw const FormatException('العقد غير مرتبط');
    final repo = _repo();
    final paths = <String>[];
    for (final photo in photos) {
      paths.add(await repo.uploadFile(sharedId, photo));
    }
    await repo.createRequest(contractId: sharedId, kind: kind, description: description.trim(), priority: priority, payload: payload, photoPaths: paths);
    await load();
  }

  Future<void> respond(RentRequest request, RentRequestStatus status, {String? reply, Map<String, dynamic>? payload}) async {
    await _repo().respondToRequest(request.id, status: status, reply: reply, payload: payload);
    await load();
  }

  Future<void> acceptRenewal(RentRequest request) async {
    await _repo().acceptRenewal(request.id);
    await load();
  }

  Future<void> approveDeposit(RentRequest request) async {
    await _repo().approveDeposit(request.id);
    await load();
  }

  // ── المزامنة للنسخة المحلية ─────────────────────────────────────

  /// يطبّق حالة الخادم على العقود المحلية بشكل آمن للتكرار: كل خطوة
  /// تتحقق إنها ما انطبقت أصلاً قبل ما تكتب (فتح التطبيق مرتين ما
  /// بيسجّل نفس الدفعة مرتين بـ«المال»).
  Future<void> _syncLocal(SharedRentState remote) async {
    final me = uid;
    if (me == null) return;
    for (final shared in remote.contracts) {
      try {
        final landlord = shared.landlordUserId == me;
        var local = _rent.bySharedId(shared.id);
        if (local == null && !landlord && shared.status == SharedRentStatus.active) {
          local = await _rent.importSharedAsTenant(shared);
        }
        if (local == null) continue;

        // تجديد مقبول: نهاية العقد على الخادم صارت أبعد.
        if (shared.endDate.isAfter(local.endDate)) {
          final start = DateTime(local.endDate.year, local.endDate.month + 1);
          await _rent.applyRenewal(local.id, rent: shared.monthlyRent, start: start, months: monthsBetween(start, shared.endDate), deposit: shared.deposit);
        }

        final payments = [...remote.payments(shared.id)]..sort((a, b) => (a.createdAt ?? DateTime(0)).compareTo(b.createdAt ?? DateTime(0)));
        for (final item in payments) {
          final current = _rent.bySharedId(shared.id)!;
          final payment = current.paymentFor(item.period);
          if (payment == null) continue;
          if (item.status == SharedRentPaymentStatus.confirmed) {
            if (!payment.isSettledLocally) {
              await _rent.markPaid(contractId: current.id, paymentId: payment.id, amount: item.amount, paidAt: item.paidAt ?? item.confirmedAt ?? DateTime.now(), method: _method(item.method), reference: item.reference, sharedPaymentId: item.id, receiptNumber: item.receiptNumber);
            } else if (payment.awaitingConfirmation && payment.sharedPaymentId == item.id) {
              await _rent.confirmReported(current.id, payment.id, receiptNumber: item.receiptNumber);
            }
          } else if (item.status == SharedRentPaymentStatus.rejected && !landlord && payment.awaitingConfirmation && payment.sharedPaymentId == item.id) {
            await _rent.revertPayment(current.id, payment.id);
          }
        }

        for (final request in remote.requests(shared.id)) {
          final current = _rent.bySharedId(shared.id)!;
          if (request.kind == RentRequestKind.postpone && request.status == RentRequestStatus.accepted) {
            final period = request.postponePeriod;
            final to = request.postponeTo;
            if (period != null && to != null) await _rent.postponePayment(current.id, period, to);
          }
          if (request.kind == RentRequestKind.deposit && request.status == RentRequestStatus.accepted && !current.depositSettled) {
            await _rent.settleDeposit(current.id, landlord ? 0 : (shared.deposit - request.deductionsTotal).clamp(0, double.infinity));
          }
        }
      } on FormatException {
        // تحقّق متوقَّع (مثلاً المستأجر ما عنده حساب بـ«المال» بعد) —
        // يُعاد تطبيقه بالتحميل التالي، ولا يستاهل تقرير عطل.
      } catch (error, stackTrace) {
        reportSyncFailure('SharedRentController._syncLocal ${shared.id}', error, stackTrace);
      }
    }
  }
}

RentPaymentMethod _method(String? name) => RentPaymentMethod.values.where((item) => item.name == name).firstOrNull ?? RentPaymentMethod.bankTransfer;
