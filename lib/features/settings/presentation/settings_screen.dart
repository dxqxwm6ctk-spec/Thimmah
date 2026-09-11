import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/backup/backup_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../people/presentation/people_controller.dart';
import '../../finance/presentation/finance_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final auth = ref.watch(authControllerProvider);
    return ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 100), children: [
        Text(l10n.settings, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        Text(l10n.settingsSubtitle, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 20),
        Card(child: Column(children: [_setting(Icons.person_outline, l10n.profile, l10n.profile), _setting(Icons.notifications_none, l10n.reminders, l10n.reminders), _setting(Icons.lock_outline, l10n.privacy, l10n.hideAmounts, trailing: Switch(value: settings.hideAmounts, onChanged: (value) => ref.read(settingsControllerProvider.notifier).setHideAmounts(value))), _setting(Icons.cloud_outlined, l10n.backup, l10n.backup, onTap: () => _backupMenu(context, ref))])),
        const SizedBox(height: 16),
        Card(child: Column(children: [_setting(Icons.dark_mode_outlined, l10n.darkMode, _themeLabel(settings.themeChoice, l10n), trailing: DropdownButton<ThemeChoice>(value: settings.themeChoice, underline: const SizedBox.shrink(), items: [DropdownMenuItem(value: ThemeChoice.system, child: Text(l10n.themeSystem)), DropdownMenuItem(value: ThemeChoice.light, child: Text(l10n.themeLight)), DropdownMenuItem(value: ThemeChoice.dark, child: Text(l10n.themeDark))], onChanged: (value) { if (value != null) ref.read(settingsControllerProvider.notifier).setTheme(value); })), _setting(Icons.language_outlined, l10n.language, settings.languageCode == 'ar' ? l10n.arabic : l10n.english, trailing: DropdownButton<String>(value: settings.languageCode, underline: const SizedBox.shrink(), items: [DropdownMenuItem(value: 'ar', child: Text(l10n.arabic)), DropdownMenuItem(value: 'en', child: Text(l10n.english))], onChanged: (value) { if (value != null) ref.read(settingsControllerProvider.notifier).setLanguage(value); }))])) ,
        if (auth.status == AuthStatus.authenticated) Card(child: ListTile(leading: const Icon(Icons.logout, color: AppTheme.blue), title: const Text('تسجيل الخروج'), onTap: () => ref.read(authControllerProvider.notifier).logout())),
      ]);
  }

  String _themeLabel(ThemeChoice choice, AppLocalizations l10n) => switch (choice) { ThemeChoice.system => l10n.themeSystem, ThemeChoice.light => l10n.themeLight, ThemeChoice.dark => l10n.themeDark };

  Widget _setting(IconData icon, String title, String subtitle, {Widget? trailing, VoidCallback? onTap}) => ListTile(onTap: onTap, leading: Icon(icon, color: AppTheme.blue), title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)), subtitle: Text(subtitle), trailing: trailing ?? const Icon(Icons.chevron_left_rounded));

  Future<void> _backupMenu(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(context: context, showDragHandle: true, builder: (sheetContext) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [ListTile(leading: const Icon(Icons.file_upload_outlined), title: Text(l10n.backup), onTap: () async { Navigator.pop(sheetContext); final people = ref.read(peopleControllerProvider).valueOrNull; final finance = ref.read(financeControllerProvider).valueOrNull; if (people == null || finance == null) return; try { await ref.read(backupServiceProvider).exportData(people: people, finance: finance); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.backupExported))); } on BackupException catch (error) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message))); } }), ListTile(leading: const Icon(Icons.file_download_outlined), title: Text(l10n.backupRestored), onTap: () async { Navigator.pop(sheetContext); final confirmed = await showDialog<bool>(context: context, builder: (dialogContext) => AlertDialog(title: Text(l10n.backup), content: Text(l10n.backupReplaceWarning), actions: [TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.cancel)), FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.okay))])) ?? false; if (!confirmed || !context.mounted) return; try { final data = await ref.read(backupServiceProvider).importData(); await ref.read(peopleControllerProvider.notifier).replacePeople(data.people); await ref.read(financeControllerProvider.notifier).replaceSnapshot(data.finance); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.backupRestored))); } on BackupException catch (error) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message))); } on FormatException catch (error) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message))); } } )])));
  }
}
