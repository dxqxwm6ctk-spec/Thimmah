import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/features/shared_debt/domain/shared_debt.dart';

void main() {
  group('SharedDebtBalance', () {
    test('remaining is original minus active payments', () {
      final debt = SharedDebt(id: 'd1', createdByUserId: 'u1', originalAmount: 100);
      final payments = [
        SharedDebtPayment(id: 'p1', sharedDebtId: 'd1', createdByUserId: 'u1', amount: 30),
        SharedDebtPayment(id: 'p2', sharedDebtId: 'd1', createdByUserId: 'u2', amount: 20),
      ];
      final balance = SharedDebtBalance.compute(debt, payments);
      expect(balance.paid, 50);
      expect(balance.remaining, 50);
      expect(balance.isSettled, isFalse);
    });

    test('voided payments do not count toward paid', () {
      final debt = SharedDebt(id: 'd1', createdByUserId: 'u1', originalAmount: 100);
      final payments = [
        SharedDebtPayment(id: 'p1', sharedDebtId: 'd1', createdByUserId: 'u1', amount: 30),
        SharedDebtPayment(
          id: 'p2',
          sharedDebtId: 'd1',
          createdByUserId: 'u2',
          amount: 20,
          status: SharedDebtPaymentStatus.voided,
        ),
      ];
      final balance = SharedDebtBalance.compute(debt, payments);
      expect(balance.paid, 30);
      expect(balance.remaining, 70);
    });

    test('payments from other shared debts are ignored', () {
      final debt = SharedDebt(id: 'd1', createdByUserId: 'u1', originalAmount: 100);
      final payments = [
        SharedDebtPayment(id: 'p1', sharedDebtId: 'd1', createdByUserId: 'u1', amount: 30),
        SharedDebtPayment(id: 'p2', sharedDebtId: 'other', createdByUserId: 'u1', amount: 999),
      ];
      final balance = SharedDebtBalance.compute(debt, payments);
      expect(balance.paid, 30);
    });

    test('fully paid debt is settled', () {
      final debt = SharedDebt(id: 'd1', createdByUserId: 'u1', originalAmount: 100);
      final payments = [
        SharedDebtPayment(id: 'p1', sharedDebtId: 'd1', createdByUserId: 'u1', amount: 60),
        SharedDebtPayment(id: 'p2', sharedDebtId: 'd1', createdByUserId: 'u2', amount: 40),
      ];
      final balance = SharedDebtBalance.compute(debt, payments);
      expect(balance.remaining, 0);
      expect(balance.isSettled, isTrue);
    });

    test('multiple payments accumulate correctly, second payment leaves correct remainder', () {
      final debt = SharedDebt(id: 'd1', createdByUserId: 'u1', originalAmount: 100);
      final afterFirst = SharedDebtBalance.compute(debt, [
        SharedDebtPayment(id: 'p1', sharedDebtId: 'd1', createdByUserId: 'u1', amount: 30),
      ]);
      expect(afterFirst.remaining, 70);
      final afterSecond = SharedDebtBalance.compute(debt, [
        SharedDebtPayment(id: 'p1', sharedDebtId: 'd1', createdByUserId: 'u1', amount: 30),
        SharedDebtPayment(id: 'p2', sharedDebtId: 'd1', createdByUserId: 'u1', amount: 20),
      ]);
      expect(afterSecond.remaining, 50);
    });
  });

  group('SharedDebt', () {
    test('is pending until a counterparty accepts', () {
      final debt = SharedDebt(id: 'd1', createdByUserId: 'u1', originalAmount: 100);
      expect(debt.isPending, isTrue);
      final accepted = debt.copyWith(counterpartyUserId: 'u2');
      expect(accepted.isPending, isFalse);
    });

    test('copyWith never changes originalAmount (no such parameter exists)', () {
      final debt = SharedDebt(id: 'd1', createdByUserId: 'u1', originalAmount: 100);
      final updated = debt.copyWith(status: SharedDebtStatus.settled);
      expect(updated.originalAmount, 100);
      expect(updated.status, SharedDebtStatus.settled);
    });

    test('round-trips through JSON without losing fields', () {
      final debt = SharedDebt(
        id: 'd1',
        createdByUserId: 'u1',
        counterpartyUserId: 'u2',
        ownerPersonId: 'p1',
        originalAmount: 100,
        currency: 'JOD',
        description: 'قرض',
        status: SharedDebtStatus.active,
        createdAt: DateTime(2026, 9, 1),
        updatedAt: DateTime(2026, 9, 2),
      );
      final restored = SharedDebt.fromJson(debt.toJson());
      expect(restored.id, debt.id);
      expect(restored.createdByUserId, debt.createdByUserId);
      expect(restored.counterpartyUserId, debt.counterpartyUserId);
      expect(restored.ownerPersonId, debt.ownerPersonId);
      expect(restored.originalAmount, debt.originalAmount);
      expect(restored.description, debt.description);
      expect(restored.status, debt.status);
    });

    test('defaults status to active when missing from JSON (legacy compatibility)', () {
      final restored = SharedDebt.fromJson({
        'id': 'd1',
        'createdByUserId': 'u1',
        'originalAmount': 100,
      });
      expect(restored.status, SharedDebtStatus.active);
      expect(restored.currency, 'JOD');
    });
  });

  group('SharedDebtInvitation', () {
    test('is pending only in the pending state', () {
      final invitation = SharedDebtInvitation(
        id: 'i1',
        sharedDebtId: 'd1',
        inviterUserId: 'u1',
        inviteeUserId: 'u2',
      );
      expect(invitation.isPending, isTrue);
      final accepted = invitation.copyWith(status: SharedDebtInvitationStatus.accepted);
      expect(accepted.isPending, isFalse);
    });

    test('round-trips through JSON', () {
      final invitation = SharedDebtInvitation(
        id: 'i1',
        sharedDebtId: 'd1',
        inviterUserId: 'u1',
        inviteeUserId: 'u2',
        status: SharedDebtInvitationStatus.declined,
        createdAt: DateTime(2026, 9, 1),
        respondedAt: DateTime(2026, 9, 2),
      );
      final restored = SharedDebtInvitation.fromJson(invitation.toJson());
      expect(restored.status, SharedDebtInvitationStatus.declined);
      expect(restored.inviterUserId, 'u1');
      expect(restored.inviteeUserId, 'u2');
    });
  });

  group('SharedDebtPayment', () {
    test('isActive reflects status', () {
      final active = SharedDebtPayment(id: 'p1', sharedDebtId: 'd1', createdByUserId: 'u1', amount: 10);
      final voided = SharedDebtPayment(
        id: 'p2',
        sharedDebtId: 'd1',
        createdByUserId: 'u1',
        amount: 10,
        status: SharedDebtPaymentStatus.voided,
      );
      expect(active.isActive, isTrue);
      expect(voided.isActive, isFalse);
    });

    test('round-trips through JSON including idempotency key', () {
      final payment = SharedDebtPayment(
        id: 'p1',
        sharedDebtId: 'd1',
        createdByUserId: 'u1',
        amount: 25,
        note: 'دفعة أولى',
        idempotencyKey: 'key-123',
      );
      final restored = SharedDebtPayment.fromJson(payment.toJson());
      expect(restored.amount, 25);
      expect(restored.note, 'دفعة أولى');
      expect(restored.idempotencyKey, 'key-123');
    });
  });
}
