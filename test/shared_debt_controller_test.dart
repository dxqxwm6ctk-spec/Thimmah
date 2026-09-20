import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/features/shared_debt/domain/shared_debt.dart';
import 'package:thimmah/features/shared_debt/domain/shared_debt_repository.dart';
import 'package:thimmah/features/shared_debt/presentation/shared_debt_controller.dart';

/// مستودع وهمي بذاكرة — يحاكي RLS/trigger القاعدة بأبسط شكل ممكن
/// (فحص المشاركة، منع تجاوز الرصيد، الفهرس الجزئي لدعوة واحدة معلّقة)
/// حتى نتحقّق من سلوك [SharedDebtController] بلا شبكة حقيقية.
class MemorySharedDebtRepository implements SharedDebtRepository {
  MemorySharedDebtRepository(this.uid);
  final String uid;

  final List<SharedDebt> debts = [];
  final List<SharedDebtPayment> payments = [];
  final List<SharedDebtInvitation> invitations = [];
  final Map<String, ({String uid, String displayName})> directory = {};
  int nextId = 1;
  String _id() => 'id${nextId++}';

  @override
  Future<List<SharedDebt>> loadSharedDebts() async =>
      debts.where((debt) => debt.createdByUserId == uid || debt.counterpartyUserId == uid).toList();

  @override
  Future<List<SharedDebtPayment>> loadPayments(String sharedDebtId) async =>
      payments.where((payment) => payment.sharedDebtId == sharedDebtId).toList();

  @override
  Future<List<SharedDebtInvitation>> loadInvitations() async =>
      invitations.where((invitation) => invitation.inviterUserId == uid || invitation.inviteeUserId == uid).toList();

  @override
  Future<SharedDebt> createSharedDebt({
    required double originalAmount,
    String currency = 'JOD',
    String description = '',
    String? ownerPersonId,
  }) async {
    if (originalAmount <= 0) throw const FormatException('المبلغ يجب أن يكون أكبر من صفر');
    final debt = SharedDebt(
      id: _id(),
      createdByUserId: uid,
      ownerPersonId: ownerPersonId,
      originalAmount: originalAmount,
      currency: currency,
      description: description,
    );
    debts.add(debt);
    return debt;
  }

  @override
  Future<({String uid, String displayName})?> findUserByEmail(String email) async {
    final found = directory[email];
    if (found == null) return null;
    if (found.uid == uid) throw const FormatException('لا يمكن مشاركة دَين مع نفسك');
    return found;
  }

  @override
  Future<SharedDebtInvitation> sendInvitation({required String sharedDebtId, required String inviteeUserId}) async {
    final hasPending = invitations.any((invitation) => invitation.sharedDebtId == sharedDebtId && invitation.isPending);
    if (hasPending) throw const FormatException('في دعوة معلّقة لهذا الدَّين أصلاً');
    final invitation = SharedDebtInvitation(id: _id(), sharedDebtId: sharedDebtId, inviterUserId: uid, inviteeUserId: inviteeUserId);
    invitations.add(invitation);
    return invitation;
  }

  @override
  Future<void> acceptInvitation(String invitationId) async {
    final index = invitations.indexWhere((invitation) => invitation.id == invitationId);
    final invitation = invitations[index].copyWith(status: SharedDebtInvitationStatus.accepted, respondedAt: DateTime.now());
    invitations[index] = invitation;
    final debtIndex = debts.indexWhere((debt) => debt.id == invitation.sharedDebtId);
    debts[debtIndex] = debts[debtIndex].copyWith(counterpartyUserId: uid);
  }

  @override
  Future<void> declineInvitation(String invitationId) => _respond(invitationId, SharedDebtInvitationStatus.declined);

  @override
  Future<void> cancelInvitation(String invitationId) => _respond(invitationId, SharedDebtInvitationStatus.cancelled);

  Future<void> _respond(String invitationId, SharedDebtInvitationStatus status) async {
    final index = invitations.indexWhere((invitation) => invitation.id == invitationId);
    invitations[index] = invitations[index].copyWith(status: status, respondedAt: DateTime.now());
  }

  final Set<String> _usedIdempotencyKeys = {};

  @override
  Future<SharedDebtPayment> addPayment({
    required String sharedDebtId,
    required double amount,
    String note = '',
    required String idempotencyKey,
  }) async {
    if (amount <= 0) throw const FormatException('المبلغ يجب أن يكون أكبر من صفر');
    final dedupeKey = '$sharedDebtId:$idempotencyKey';
    if (_usedIdempotencyKeys.contains(dedupeKey)) {
      return payments.firstWhere((payment) => payment.idempotencyKey == idempotencyKey && payment.sharedDebtId == sharedDebtId);
    }
    final debt = debts.firstWhere((debt) => debt.id == sharedDebtId);
    final balance = SharedDebtBalance.compute(debt, payments);
    if (amount > balance.remaining + 0.01) {
      throw const SharedDebtOverpaymentException('المبلغ أكبر من المتبقي');
    }
    _usedIdempotencyKeys.add(dedupeKey);
    final payment = SharedDebtPayment(id: _id(), sharedDebtId: sharedDebtId, createdByUserId: uid, amount: amount, note: note, idempotencyKey: idempotencyKey);
    payments.add(payment);
    return payment;
  }

  @override
  Future<void> settle(String sharedDebtId) async {
    final index = debts.indexWhere((debt) => debt.id == sharedDebtId);
    debts[index] = debts[index].copyWith(status: SharedDebtStatus.settled);
  }

  @override
  Future<void> cancel(String sharedDebtId) async {
    final index = debts.indexWhere((debt) => debt.id == sharedDebtId);
    debts[index] = debts[index].copyWith(status: SharedDebtStatus.cancelled);
  }
}

void main() {
  group('SharedDebtController', () {
    test('with no repository (unavailable), state resolves to empty data, not an error', () async {
      final controller = SharedDebtController(null);
      await Future<void>.delayed(Duration.zero);
      expect(controller.state.value?.debts, isEmpty);
      expect(controller.state.hasError, isFalse);
    });

    test('createSharedDebt adds it and reflects in state', () async {
      final repo = MemorySharedDebtRepository('u1');
      final controller = SharedDebtController(repo);
      await Future<void>.delayed(Duration.zero);
      await controller.createSharedDebt(originalAmount: 100, description: 'قرض');
      expect(controller.state.value?.debts.length, 1);
      expect(controller.state.value?.debts.first.originalAmount, 100);
      expect(controller.state.value?.debts.first.isPending, isTrue);
    });

    test('invitation lifecycle: send, accept, counterparty attaches', () async {
      final repo = MemorySharedDebtRepository('u1');
      final controller = SharedDebtController(repo);
      await Future<void>.delayed(Duration.zero);
      final debt = await controller.createSharedDebt(originalAmount: 50);
      await controller.sendInvitation(sharedDebtId: debt.id, inviteeUserId: 'u2');
      expect(controller.state.value?.pendingReceivedInvitations.length, 1);

      // محاكاة قبول الطرف الثاني: مستودع منفصل بـuid تبع u2 (نفس
      // الشجرة/البيانات — يحاكي جلسة ثانية على نفس القاعدة)، لأن
      // acceptInvitation الحقيقي يلصق uid صاحب المستودع نفسه.
      final asCounterparty = MemorySharedDebtRepository('u2')
        ..debts.addAll(repo.debts)
        ..invitations.addAll(repo.invitations);
      final invitationId = asCounterparty.invitations.first.id;
      await asCounterparty.acceptInvitation(invitationId);
      // ننسخ النتيجة يدوياً لمستودع controller الأصلي لأن هالاختبار
      // بيحاكي جهازين منفصلين بلا شبكة حقيقية بينهما.
      repo.debts
        ..clear()
        ..addAll(asCounterparty.debts);
      repo.invitations
        ..clear()
        ..addAll(asCounterparty.invitations);
      await controller.load();
      expect(controller.state.value?.debts.first.counterpartyUserId, 'u2');
      expect(controller.state.value?.debts.first.isPending, isFalse);
    });

    test('a second pending invitation for the same debt is rejected', () async {
      final repo = MemorySharedDebtRepository('u1');
      final controller = SharedDebtController(repo);
      await Future<void>.delayed(Duration.zero);
      final debt = await controller.createSharedDebt(originalAmount: 50);
      await controller.sendInvitation(sharedDebtId: debt.id, inviteeUserId: 'u2');
      expect(
        () => controller.sendInvitation(sharedDebtId: debt.id, inviteeUserId: 'u3'),
        throwsA(isA<FormatException>()),
      );
    });

    test('addPayment updates the derived balance', () async {
      final repo = MemorySharedDebtRepository('u1');
      final controller = SharedDebtController(repo);
      await Future<void>.delayed(Duration.zero);
      final debt = await controller.createSharedDebt(originalAmount: 100);
      await controller.addPayment(sharedDebtId: debt.id, amount: 40);
      final updatedDebt = controller.state.value!.debts.first;
      final balance = controller.state.value!.balanceOf(updatedDebt);
      expect(balance.paid, 40);
      expect(balance.remaining, 60);
    });

    test('overpayment is rejected and surfaces as SharedDebtOverpaymentException', () async {
      final repo = MemorySharedDebtRepository('u1');
      final controller = SharedDebtController(repo);
      await Future<void>.delayed(Duration.zero);
      final debt = await controller.createSharedDebt(originalAmount: 100);
      await controller.addPayment(sharedDebtId: debt.id, amount: 60);
      expect(
        () => controller.addPayment(sharedDebtId: debt.id, amount: 50),
        throwsA(isA<SharedDebtOverpaymentException>()),
      );
    });

    test('retrying addPayment with the same idempotency key does not double-charge', () async {
      final repo = MemorySharedDebtRepository('u1');
      final controller = SharedDebtController(repo);
      await Future<void>.delayed(Duration.zero);
      final debt = await controller.createSharedDebt(originalAmount: 100);
      await controller.addPayment(sharedDebtId: debt.id, amount: 30, idempotencyKey: 'retry-key');
      // إعادة نفس المفتاح — يفترض ما يضيف دفعة تانية.
      await controller.addPayment(sharedDebtId: debt.id, amount: 30, idempotencyKey: 'retry-key');
      expect(repo.payments.length, 1);
    });

    test('settle changes status and is reflected in state', () async {
      final repo = MemorySharedDebtRepository('u1');
      final controller = SharedDebtController(repo);
      await Future<void>.delayed(Duration.zero);
      final debt = await controller.createSharedDebt(originalAmount: 100);
      await controller.settle(debt.id);
      expect(controller.state.value?.debts.first.isSettled, isTrue);
    });

    test('privacy: loadSharedDebts never returns a debt the user is not party to', () async {
      final repo = MemorySharedDebtRepository('attacker');
      // دَين بين مستخدمين مختلفين تماماً — لا علاقة لـ"attacker" فيه.
      repo.debts.add(const SharedDebt(id: 'victim-debt', createdByUserId: 'victim1', counterpartyUserId: 'victim2', originalAmount: 500));
      final controller = SharedDebtController(repo);
      await Future<void>.delayed(Duration.zero);
      expect(controller.state.value?.debts, isEmpty);
    });

    test('cannot share a debt with yourself', () async {
      final repo = MemorySharedDebtRepository('u1');
      repo.directory['me@example.com'] = (uid: 'u1', displayName: 'أنا');
      final controller = SharedDebtController(repo);
      await Future<void>.delayed(Duration.zero);
      expect(
        () => controller.findUserByEmail('me@example.com'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
