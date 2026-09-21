import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/features/shared_debt/domain/shared_debt.dart';
import 'package:thimmah/features/shared_debt/presentation/shared_debt_notification.dart';

void main() {
  group('deriveSharedDebtNotifications', () {
    test('a pending invitation received by the current user becomes invitationReceived', () {
      final invitation = SharedDebtInvitation(id: 'i1', sharedDebtId: 'd1', inviterUserId: 'u1', inviteeUserId: 'u2', createdAt: DateTime(2026, 9, 1));
      final debt = SharedDebt(id: 'd1', createdByUserId: 'u1', originalAmount: 100);

      final result = deriveSharedDebtNotifications(invitations: [invitation], debts: [debt], currentUid: 'u2');

      expect(result, hasLength(1));
      expect(result.first.type, SharedDebtNotificationType.invitationReceived);
      expect(result.first.debt?.id, 'd1');
    });

    test('a pending invitation the current user sent (not received) produces no notification', () {
      final invitation = SharedDebtInvitation(id: 'i1', sharedDebtId: 'd1', inviterUserId: 'u1', inviteeUserId: 'u2');
      final result = deriveSharedDebtNotifications(invitations: [invitation], debts: const [], currentUid: 'u1');
      expect(result, isEmpty, reason: 'المُرسِل ما يحتاج يُشعر بدعوته هو نفسه');
    });

    test('an accepted invitation notifies the original inviter, not the invitee', () {
      final invitation = SharedDebtInvitation(
        id: 'i1', sharedDebtId: 'd1', inviterUserId: 'u1', inviteeUserId: 'u2',
        status: SharedDebtInvitationStatus.accepted, respondedAt: DateTime(2026, 9, 2),
      );
      final asInviter = deriveSharedDebtNotifications(invitations: [invitation], debts: const [], currentUid: 'u1');
      final asInvitee = deriveSharedDebtNotifications(invitations: [invitation], debts: const [], currentUid: 'u2');

      expect(asInviter, hasLength(1));
      expect(asInviter.first.type, SharedDebtNotificationType.invitationAccepted);
      expect(asInvitee, isEmpty, reason: 'المدعو أصلاً يعرف إنه قبل — الإشعار للمُرسِل اللي بده يعرف النتيجة');
    });

    test('a declined invitation notifies the original inviter', () {
      final invitation = SharedDebtInvitation(
        id: 'i1', sharedDebtId: 'd1', inviterUserId: 'u1', inviteeUserId: 'u2',
        status: SharedDebtInvitationStatus.declined, respondedAt: DateTime(2026, 9, 2),
      );
      final result = deriveSharedDebtNotifications(invitations: [invitation], debts: const [], currentUid: 'u1');
      expect(result, hasLength(1));
      expect(result.first.type, SharedDebtNotificationType.invitationDeclined);
    });

    test('a cancelled invitation produces no notification for either party', () {
      final invitation = SharedDebtInvitation(id: 'i1', sharedDebtId: 'd1', inviterUserId: 'u1', inviteeUserId: 'u2', status: SharedDebtInvitationStatus.cancelled);
      expect(deriveSharedDebtNotifications(invitations: [invitation], debts: const [], currentUid: 'u1'), isEmpty);
      expect(deriveSharedDebtNotifications(invitations: [invitation], debts: const [], currentUid: 'u2'), isEmpty);
    });

    test('notifications sort newest first by occurredAt', () {
      final older = SharedDebtInvitation(id: 'i1', sharedDebtId: 'd1', inviterUserId: 'u1', inviteeUserId: 'u2', createdAt: DateTime(2026, 9, 1));
      final newer = SharedDebtInvitation(id: 'i2', sharedDebtId: 'd2', inviterUserId: 'u1', inviteeUserId: 'u2', createdAt: DateTime(2026, 9, 5));

      final result = deriveSharedDebtNotifications(invitations: [older, newer], debts: const [], currentUid: 'u2');

      expect(result.map((n) => n.id).toList(), ['i2', 'i1']);
    });

    test('a privacy-irrelevant invitation between two other users never appears for an unrelated third user', () {
      final invitation = SharedDebtInvitation(id: 'i1', sharedDebtId: 'd1', inviterUserId: 'u1', inviteeUserId: 'u2', createdAt: DateTime(2026, 9, 1));
      final result = deriveSharedDebtNotifications(invitations: [invitation], debts: const [], currentUid: 'someone-else');
      expect(result, isEmpty);
    });
  });
}
