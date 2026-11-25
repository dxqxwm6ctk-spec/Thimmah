import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/auth/account_deletion_service.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../l10n/app_localizations.dart';

class DeleteAccountConfirmDialog extends ConsumerStatefulWidget {
  const DeleteAccountConfirmDialog({super.key, required this.countsMessage});

  final String countsMessage;

  static Future<bool?> show(BuildContext context, String countsMessage) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DeleteAccountConfirmDialog(countsMessage: countsMessage),
    );
  }

  @override
  ConsumerState<DeleteAccountConfirmDialog> createState() => _DeleteAccountConfirmDialogState();
}

class _DeleteAccountConfirmDialogState extends ConsumerState<DeleteAccountConfirmDialog> {
  final _confirmController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final text = _confirmController.text.trim();
    final canDelete = text == 'حذف' || text == 'delete';

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.delete_forever_rounded, color: AppTheme.negativeOn(brightness)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.deleteAccountConfirmTitle,
              style: AppTheme.sectionStyle.copyWith(color: AppTheme.negativeOn(brightness)),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.countsMessage,
              style: AppTheme.bodyStyle,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.negativeBgOn(brightness),
                borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                border: Border.all(color: AppTheme.negativeOn(brightness).withValues(alpha: .3)),
              ),
              child: Text(
                l10n.deleteAccountTypeConfirmHint,
                style: AppTheme.labelStyle.copyWith(
                  color: AppTheme.negativeOn(brightness),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmController,
              autofocus: true,
              decoration: InputDecoration(
                hintText: 'حذف',
                isDense: true,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppTheme.radiusInput),
                  borderSide: BorderSide(color: AppTheme.negativeOn(brightness), width: 1.5),
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: !canDelete || _isSubmitting
              ? null
              : () async {
                  setState(() => _isSubmitting = true);
                  final nav = Navigator.of(context);
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    final service = ref.read(accountDeletionServiceProvider);
                    await service.deleteAccount();
                    if (mounted) {
                      if (nav.canPop()) nav.pop(true);
                    }
                  } catch (e) {
                    if (mounted) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(userFacingError(e))),
                      );
                    }
                  } finally {
                    if (mounted) setState(() => _isSubmitting = false);
                  }
                },
          style: FilledButton.styleFrom(
            backgroundColor: AppTheme.negativeOn(brightness),
          ),
          child: Text(l10n.confirmDeleteForever),
        ),
      ],
    );
  }
}
