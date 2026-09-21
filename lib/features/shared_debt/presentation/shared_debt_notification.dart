import '../domain/shared_debt.dart';

/// نوع الإشعار — كل نوع له نص وأيقونة وفعل مختلف بالواجهة.
enum SharedDebtNotificationType {
  /// دعوة واردة معلّقة — تحتاج فعل (قبول/رفض).
  invitationReceived,

  /// دعوة أرسلتها هي وقُبلت.
  invitationAccepted,

  /// دعوة أرسلتها هي ورُفضت.
  invitationDeclined,
}

/// إشعار واحد داخل قائمة الإشعارات — مُشتق بالكامل من
/// [SharedDebtInvitation]، بلا جدول جديد بالقاعدة. كل إشعار "للقراءة"
/// فقط (derived state)، فمفهوم "مقروء/غير مقروء" هون محلي على الجهاز
/// فقط (`SharedPreferences`)، مش عمود بالقاعدة — راجع
/// `SharedDebtNotificationController` لتفصيل السبب.
class SharedDebtNotification {
  const SharedDebtNotification({
    required this.id,
    required this.type,
    required this.invitation,
    this.debt,
  });

  /// نفس معرّف الدعوة — كل دعوة تنتج إشعاراً واحداً بالضبط.
  final String id;
  final SharedDebtNotificationType type;
  final SharedDebtInvitation invitation;

  /// الدَّين المرتبط — قد يكون `null` لو ما وصل بعد ضمن `SharedDebtState.debts`
  /// (نادر: سباق تحميل عابر).
  final SharedDebt? debt;

  /// وقت الحدث الفعلي — القبول/الرفض بيستعمل `respondedAt`، الدعوة
  /// المعلّقة بتستعمل `createdAt`. يحدّد ترتيب القائمة (الأحدث أولاً).
  DateTime? get occurredAt => switch (type) {
        SharedDebtNotificationType.invitationReceived => invitation.createdAt,
        SharedDebtNotificationType.invitationAccepted ||
        SharedDebtNotificationType.invitationDeclined =>
          invitation.respondedAt ?? invitation.createdAt,
      };
}

/// يشتق قائمة الإشعارات من حالة [SharedDebtState] — بلا أي تخزين
/// إضافي، القائمة نفسها انعكاس مباشر لحالة الدعوات الحالية.
///
/// **لماذا هون لا داخل `SharedDebtState` نفسها**: الاشتقاق منطق عرض
/// (ترتيب، تصنيف نوع الحدث حسب منظور المستخدم الحالي)، لا جزء من
/// حالة البيانات الخام — نفس مبدأ فصل `balanceOf`/`debtOfInvitation`
/// الموجود أصلاً.
List<SharedDebtNotification> deriveSharedDebtNotifications({
  required List<SharedDebtInvitation> invitations,
  required List<SharedDebt> debts,
  required String currentUid,
}) {
  final notifications = <SharedDebtNotification>[];
  for (final invitation in invitations) {
    final debt = debts.where((item) => item.id == invitation.sharedDebtId).firstOrNull;
    if (invitation.status == SharedDebtInvitationStatus.pending && invitation.inviteeUserId == currentUid) {
      notifications.add(SharedDebtNotification(id: invitation.id, type: SharedDebtNotificationType.invitationReceived, invitation: invitation, debt: debt));
    } else if (invitation.status == SharedDebtInvitationStatus.accepted && invitation.inviterUserId == currentUid) {
      notifications.add(SharedDebtNotification(id: invitation.id, type: SharedDebtNotificationType.invitationAccepted, invitation: invitation, debt: debt));
    } else if (invitation.status == SharedDebtInvitationStatus.declined && invitation.inviterUserId == currentUid) {
      notifications.add(SharedDebtNotification(id: invitation.id, type: SharedDebtNotificationType.invitationDeclined, invitation: invitation, debt: debt));
    }
  }
  notifications.sort((a, b) {
    final aTime = a.occurredAt;
    final bTime = b.occurredAt;
    if (aTime == null || bTime == null) return 0;
    return bTime.compareTo(aTime);
  });
  return notifications;
}
