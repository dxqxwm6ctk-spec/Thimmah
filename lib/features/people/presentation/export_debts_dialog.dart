import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/errors/user_facing_error.dart';
import '../../../core/export/export_service.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/person.dart';

class ExportDebtsDialog extends ConsumerStatefulWidget {
  const ExportDebtsDialog({super.key, required this.person});

  final Person person;

  static Future<void> show(BuildContext context, Person person) {
    return showDialog<void>(
      context: context,
      builder: (context) => ExportDebtsDialog(person: person),
    );
  }

  @override
  ConsumerState<ExportDebtsDialog> createState() => _ExportDebtsDialogState();
}

class _ExportDebtsDialogState extends ConsumerState<ExportDebtsDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.ios_share_rounded, color: AppTheme.brassOn(brightness)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              l10n.exportTransactions,
              style: AppTheme.sectionStyle.copyWith(fontSize: 18),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.person.name,
            style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _isSubmitting ? null : () => _export('pdf'),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: Text(l10n.exportPdf),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _isSubmitting ? null : () => _export('csv'),
            icon: const Icon(Icons.table_chart_outlined),
            label: Text(l10n.exportCsv),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
      ],
    );
  }

  Future<void> _export(String format) async {
    setState(() => _isSubmitting = true);
    try {
      final service = ref.read(exportServiceProvider);
      if (format == 'pdf') {
        await service.shareDebtStatementPdf([widget.person]);
      } else {
        await service.shareDebtStatementCsv([widget.person]);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userFacingError(e))),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}
