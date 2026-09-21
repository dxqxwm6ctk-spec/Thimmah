import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';
import 'shared_debt_controller.dart';
import 'shared_debt_notification.dart';
import 'shared_debt_notification_controller.dart';

/// شاشة "الإشعارات" — قائمة كل أحداث الدَّين المشترك اللي تخص
/// المستخدم الحالي (دعوات واردة، ردود على دعوات صادرة). تُفتح من
/// جرس الإشعارات بالرئيسية، وتُعلّم كل شي "مقروء" فور فتحها.
class SharedDebtNotificationsScreen extends ConsumerStatefulWidget {
  const SharedDebtNotificationsScreen({super.key});

  @override
  ConsumerState<SharedDebtNotificationsScreen> createState() => _SharedDebtNotificationsScreenState();
}

class _SharedDebtNotificationsScreenState extends ConsumerState<SharedDebtNotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // بعد أول فريم — بلا هيك بنحاول نكتب لـprovider أثناء البناء نفسه.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(sharedDebtNotificationsLastSeenProvider.notifier).markSeenNow();
    });
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final notifications = ref.watch(sharedDebtNotificationsProvider);

    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      appBar: AppBar(title: const Text('الإشعارات')),
      body: notifications.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'ما في إشعارات بعد. أي دعوة دَين مشترك بتوصلك أو بترد عليها بتظهر هون.',
                  textAlign: TextAlign.center,
                  style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness)),
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              itemCount: notifications.length,
              itemBuilder: (context, index) => _NotificationTile(notification: notifications[index]),
            ),
    );
  }
}

class _NotificationTile extends ConsumerWidget {
  const _NotificationTile({required this.notification});
  final SharedDebtNotification notification;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final debt = notification.debt;
    final amountLabel = debt == null ? '' : formatMoney(debt.originalAmount);

    final (icon, color, title) = switch (notification.type) {
      SharedDebtNotificationType.invitationReceived => (
          Icons.mail_outline_rounded,
          AppTheme.brassOn(brightness),
          'دعوة لمشاركة دَين${amountLabel.isEmpty ? '' : ' — $amountLabel'}',
        ),
      SharedDebtNotificationType.invitationAccepted => (
          Icons.check_circle_outline_rounded,
          AppTheme.positiveOn(brightness),
          'قُبلت دعوتك لمشاركة الدَّين${amountLabel.isEmpty ? '' : ' — $amountLabel'}',
        ),
      SharedDebtNotificationType.invitationDeclined => (
          Icons.cancel_outlined,
          AppTheme.negativeOn(brightness),
          'رُفضت دعوتك لمشاركة الدَّين${amountLabel.isEmpty ? '' : ' — $amountLabel'}',
        ),
    };

    final occurredAt = notification.occurredAt;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        onTap: debt == null ? null : () => context.push('/shared-debts/${debt.id}'),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(backgroundColor: color.withValues(alpha: .16), child: Icon(icon, color: color)),
        title: Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
        subtitle: occurredAt == null
            ? null
            : Text(formatDate(occurredAt), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        trailing: notification.type == SharedDebtNotificationType.invitationReceived
            ? FilledButton(
                onPressed: () async {
                  try {
                    await ref.read(sharedDebtControllerProvider.notifier).acceptInvitation(notification.invitation.id);
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر قبول الدعوة، حاول مرة أخرى')));
                    }
                  }
                },
                child: const Text('قبول'),
              )
            : null,
      ),
    );
  }
}
