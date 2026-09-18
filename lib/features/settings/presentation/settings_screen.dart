import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/auth/account_deletion_service.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/backup/backup_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart' show formatDate;
import '../../people/presentation/people_controller.dart';
import '../../finance/presentation/finance_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final accountLabel =
        auth.user?.email ?? auth.user?.displayName ?? 'حساب مسجل';
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Text(
          l10n.settings,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        ),
        Text(l10n.settingsSubtitle, style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              _setting(Icons.person_outline, l10n.profile, l10n.profile),
              _setting(
                Icons.notifications_none,
                l10n.reminders,
                l10n.reminders,
              ),
              _setting(
                Icons.lock_outline,
                l10n.privacy,
                l10n.hideAmounts,
                trailing: Switch(
                  value: settings.hideAmounts,
                  onChanged: (value) => ref
                      .read(settingsControllerProvider.notifier)
                      .setHideAmounts(value),
                ),
              ),
              _setting(
                Icons.cloud_outlined,
                l10n.backup,
                l10n.backup,
                onTap: () => _backupMenu(context, ref),
              ),
            ],
          ),
        ),
        if (auth.status == AuthStatus.authenticated) ...[
          const SizedBox(height: 16),
          Card(
            color: AppTheme.mint.withValues(alpha: 0.08),
            child: ListTile(
              leading: const Icon(
                Icons.account_circle_outlined,
                color: AppTheme.mint,
              ),
              title: const Text(
                'الحساب المسجّل',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(accountLabel),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              _setting(
                Icons.dark_mode_outlined,
                l10n.darkMode,
                _themeLabel(settings.themeChoice, l10n),
                trailing: DropdownButton<ThemeChoice>(
                  value: settings.themeChoice,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(
                      value: ThemeChoice.system,
                      child: Text(l10n.themeSystem),
                    ),
                    DropdownMenuItem(
                      value: ThemeChoice.light,
                      child: Text(l10n.themeLight),
                    ),
                    DropdownMenuItem(
                      value: ThemeChoice.dark,
                      child: Text(l10n.themeDark),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      ref
                          .read(settingsControllerProvider.notifier)
                          .setTheme(value);
                    }
                  },
                ),
              ),
              _setting(
                Icons.language_outlined,
                l10n.language,
                settings.languageCode == 'ar' ? l10n.arabic : l10n.english,
                trailing: DropdownButton<String>(
                  value: settings.languageCode,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(value: 'ar', child: Text(l10n.arabic)),
                    DropdownMenuItem(value: 'en', child: Text(l10n.english)),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      ref
                          .read(settingsControllerProvider.notifier)
                          .setLanguage(value);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        Card(
          child: ListTile(
            leading: Icon(
              auth.status == AuthStatus.authenticated
                  ? Icons.logout
                  : Icons.login,
              color: AppTheme.blue,
            ),
            title: Text(
              auth.status == AuthStatus.authenticated
                  ? 'تسجيل الخروج'
                  : 'تسجيل الدخول',
            ),
            subtitle: auth.status == AuthStatus.authenticated
                ? null
                : const Text('احفظ بياناتك على حسابك'),
            onTap: auth.status == AuthStatus.authenticated
                ? () => _logout(ref)
                : () => context.push('/auth'),
          ),
        ),
        // حذف الحساب شرط من آبل لأي تطبيق فيه تسجيل حساب
        // (App Store Review Guideline 5.1.1(v))، ولازم يكون داخل
        // التطبيق نفسه لا برابط لموقع خارجي.
        if (auth.status == AuthStatus.authenticated) ...[
          const SizedBox(height: 16),
          Card(
            color: AppTheme.coral.withValues(alpha: 0.08),
            shape: RoundedRectangleBorder(
              side: BorderSide(color: AppTheme.coral.withValues(alpha: 0.45)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              minVerticalPadding: 16,
              leading: const CircleAvatar(
                backgroundColor: AppTheme.coral,
                child: Icon(Icons.delete_forever_outlined, color: Colors.white),
              ),
              title: const Text(
                'حذف الحساب نهائياً',
                style: TextStyle(
                  color: AppTheme.coral,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: const Text('يحذف كل بياناتك من التطبيق ويسجّل خروجك'),
              trailing: const Icon(
                Icons.chevron_left_rounded,
                color: AppTheme.coral,
              ),
              onTap: () => _confirmDeleteAccount(context, ref),
            ),
          ),
        ],
      ],
    );
  }

  /// تسجيل الخروج مع فكّ ربط RevenueCat.
  ///
  /// ضروري: `Purchases` كائن ثابت (singleton) على مستوى التطبيق، فلو ما
  /// فكّينا الربط بيضل المستخدم التالي على نفس الجهاز وارثاً اشتراك
  /// السابق. الترتيب مقصود — فكّ الربط أولاً ثم الخروج.
  Future<void> _logout(WidgetRef ref) async {
    await ref.read(authControllerProvider.notifier).logout();
  }

  String _themeLabel(ThemeChoice choice, AppLocalizations l10n) =>
      switch (choice) {
        ThemeChoice.system => l10n.themeSystem,
        ThemeChoice.light => l10n.themeLight,
        ThemeChoice.dark => l10n.themeDark,
      };

  Widget _setting(
    IconData icon,
    String title,
    String subtitle, {
    Widget? trailing,
    VoidCallback? onTap,
  }) => ListTile(
    onTap: onTap,
    leading: Icon(icon, color: AppTheme.blue),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle),
    trailing: trailing ?? const Icon(Icons.chevron_left_rounded),
  );

  /// تأكيد الحذف بخطوتين: تحذير أول، وبعده كتابة كلمة «حذف» باليد.
  /// الحذف ما إله رجعة، والضغطة الواحدة بالغلط بتمسح كل بيانات المستخدم.
  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('حذف الحساب'),
            content: const Text(
              'رح تنحذف كل بياناتك والأشخاص والديون والمعاملات المرتبطة فيها نهائياً، وبعدها رح يتم تسجيل خروجك.\n\n'
              'ما في طريقة تستعيدهم بعدها. لو بدك تحتفظ بنسخة، أطلع نسخة احتياطية أول من الإعدادات ← النسخ الاحتياطي.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppTheme.coral),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('متابعة'),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !context.mounted) return;

    final typed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            final controller = TextEditingController();
            var canDelete = false;
            return StatefulBuilder(
              builder: (builderContext, setState) => AlertDialog(
                title: const Text('تأكيد أخير'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('اكتب كلمة «حذف» للتأكيد:'),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      decoration: const InputDecoration(hintText: 'حذف'),
                      onChanged: (value) =>
                          setState(() => canDelete = value.trim() == 'حذف'),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('إلغاء'),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.coral,
                    ),
                    onPressed: canDelete
                        ? () => Navigator.pop(dialogContext, true)
                        : null,
                    child: const Text('احذف نهائياً'),
                  ),
                ],
              ),
            );
          },
        ) ??
        false;
    if (!typed || !context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(
          children: [
            CircularProgressIndicator(),
            SizedBox(width: 20),
            Expanded(child: Text('جاري حذف الحساب…')),
          ],
        ),
      ),
    );

    try {
      await ref.read(accountDeletionServiceProvider).deleteAccount();
      if (!context.mounted) return;
      Navigator.of(context).pop(); // نسكّر مؤشّر الانتظار
      // حذف حساب المصادقة بيطلق authStateChanges، والراوتر بيرجّع
      // المستخدم لشاشة الدخول لحاله — فما منتنقّل يدوياً.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('انحذفت بياناتك وتم تسجيل الخروج')),
      );
    } catch (error) {
      if (!context.mounted) return;
      Navigator.of(context).pop();
      final message = error is FormatException
          ? error.message
          : 'تعذر حذف الحساب، حاول مرة أخرى';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _backupMenu(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.file_upload_outlined),
              title: Text(l10n.backup),
              onTap: () async {
                Navigator.pop(sheetContext);
                final people = ref.read(peopleControllerProvider).valueOrNull;
                final finance = ref.read(financeControllerProvider).valueOrNull;
                if (people == null || finance == null) return;
                try {
                  await ref
                      .read(backupServiceProvider)
                      .exportData(people: people, finance: finance);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.backupExported)),
                    );
                  }
                } on BackupException catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error.message)));
                  }
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_download_outlined),
              title: Text(l10n.backupRestored),
              onTap: () async {
                Navigator.pop(sheetContext);
                // نقرأ ونتحقق من الملف *قبل* ما نسأل عن التأكيد، حتى
                // ملخّص الاستبدال يعكس محتوى حقيقي مفحوص، لا تخميناً
                // على ملف لسا ما انفتح.
                BackupData data;
                try {
                  data = await ref.read(backupServiceProvider).importData();
                } on BackupException catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error.message)));
                  }
                  return;
                } on FormatException catch (error) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(error.message)));
                  }
                  return;
                }
                if (!context.mounted) return;

                final summary = data.summary;
                final confirmed =
                    await showDialog<bool>(
                      context: context,
                      builder: (dialogContext) => AlertDialog(
                        title: Text(l10n.backup),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (summary.exportedAt != null) ...[
                              Text('تاريخ التصدير: ${formatDate(summary.exportedAt!)}'),
                              const SizedBox(height: 8),
                            ],
                            Text('الأشخاص: ${summary.peopleCount}'),
                            Text('معاملات الديون: ${summary.debtTransactionCount}'),
                            Text('الحسابات: ${summary.accountCount}'),
                            Text('العمليات المالية: ${summary.financeTransactionCount}'),
                            const SizedBox(height: 12),
                            Text(l10n.backupReplaceWarning, style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () =>
                                Navigator.pop(dialogContext, false),
                            child: Text(l10n.cancel),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(dialogContext, true),
                            child: Text(l10n.okay),
                          ),
                        ],
                      ),
                    ) ??
                    false;
                if (!confirmed || !context.mounted) return;
                try {
                  await ref
                      .read(peopleControllerProvider.notifier)
                      .replacePeople(data.people);
                  await ref
                      .read(financeControllerProvider.notifier)
                      .replaceSnapshot(data.finance);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.backupRestored)),
                    );
                  }
                } catch (error) {
                  // فشل الاستبدال هون معناه شبكة أو تخزين، لا صحة بيانات
                  // (تفحّصت أصلاً) — رسالة عامة كافية.
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(l10n.loadingError)));
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
