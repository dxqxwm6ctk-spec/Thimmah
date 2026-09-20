import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/auth/account_deletion_service.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/security/app_lock_gate.dart';
import '../../../core/settings/account_mode.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/backup/backup_service.dart';
import '../../../core/sync/storage_location_setting.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/app_page.dart' show formatDate;
import '../../business/presentation/company_controller.dart';
import '../../people/presentation/people_controller.dart';
import '../../finance/presentation/finance_controller.dart';

final biometricAvailableProvider = FutureProvider<bool>((ref) => ref.watch(biometricLockServiceProvider).isAvailable());

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final settings = ref.watch(settingsControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final biometricAvailable = ref.watch(biometricAvailableProvider).valueOrNull ?? false;
    final accountLabel =
        auth.user?.email ?? auth.user?.displayName ?? l10n.registeredAccountFallback;
    final accountMode = ref.watch(accountModeProvider);
    final isBusiness = accountMode == AccountMode.business;
    final company = ref.watch(companyControllerProvider).valueOrNull;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Text(l10n.settings, style: AppTheme.titleStyle),
        Text(l10n.settingsSubtitle, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        const SizedBox(height: 20),
        if (isBusiness) ...[
          Card(
            child: ListTile(
              onTap: () => context.push('/business/company-profile'),
              leading: Icon(Icons.storefront_outlined, color: AppTheme.brassOn(brightness)),
              title: Text(company?.name ?? 'بيانات المنشأة', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
              subtitle: Text(company?.taxId == null ? 'أضف الرقم الضريبي' : 'الرقم الضريبي: ${company!.taxId}', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
              trailing: const Icon(Icons.chevron_left_rounded),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(children: [
              _setting(brightness, Icons.groups_outlined, 'الفريق والصلاحيات', 'قريباً', onTap: () => context.push('/business/team')),
              _setting(brightness, Icons.percent_rounded, 'الضريبة والعملة', company == null ? '' : '${company.currency} • ${(company.salesTaxRate * 100).toStringAsFixed(0)}%', onTap: () => context.push('/business/company-profile')),
              _setting(brightness, Icons.tag_rounded, 'ترقيم الفواتير وقالبها', company == null ? 'INV-0001' : company.formatInvoiceNumber(company.nextInvoiceNumber)),
            ]),
          ),
          const SizedBox(height: 16),
        ],
        Card(
          child: ListTile(
            leading: Icon(isBusiness ? Icons.person_outline : Icons.storefront_outlined, color: AppTheme.brassOn(brightness)),
            title: Text(isBusiness ? 'التحويل إلى حساب فردي' : 'التحويل إلى حساب منشأة', style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
            subtitle: Text('بياناتك بالوضع الآخر تبقى محفوظة — التبديل لا يحذف شيئاً.', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: () => _switchAccountMode(context, ref, isBusiness),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              _setting(brightness, Icons.person_outline, l10n.profile, l10n.profile),
              _setting(brightness, 
                Icons.notifications_none,
                l10n.reminders,
                l10n.reminders,
              ),
              _setting(brightness, 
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
              _setting(brightness, 
                Icons.fingerprint_rounded,
                l10n.privacy,
                biometricAvailable ? l10n.biometricLockOn : l10n.biometricLockUnavailable,
                trailing: Switch(
                  value: settings.biometricLockEnabled && biometricAvailable,
                  onChanged: biometricAvailable
                      ? (value) => ref.read(settingsControllerProvider.notifier).setBiometricLockEnabled(value)
                      : null,
                ),
              ),
              _setting(brightness, 
                Icons.cloud_outlined,
                l10n.backup,
                l10n.backup,
                onTap: () => _backupMenu(context, ref),
              ),
              _setting(brightness,
                Icons.history_rounded,
                l10n.auditHistory,
                l10n.auditHistorySubtitle,
                onTap: () => context.push('/audit-history'),
              ),
              if (auth.status == AuthStatus.authenticated)
                _setting(brightness,
                  Icons.group_outlined,
                  'الذمّة المشتركة',
                  'دَيون مشتركة بينك وبين أشخاص آخرين',
                  onTap: () => context.push('/shared-debts'),
                ),
            ],
          ),
        ),
        if (auth.status == AuthStatus.authenticated) ...[
          const SizedBox(height: 16),
          Card(
            color: AppTheme.positiveBgOn(brightness),
            child: ListTile(
              leading: Icon(
                Icons.account_circle_outlined,
                color: AppTheme.positiveOn(brightness),
              ),
              title: Text(
                l10n.registeredAccount,
                style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(accountLabel, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            ),
          ),
          const SizedBox(height: 16),
          const StorageLocationCard(),
        ],
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              _setting(brightness, 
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
              _setting(brightness, 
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
              color: AppTheme.brassOn(brightness),
            ),
            title: Text(
              auth.status == AuthStatus.authenticated
                  ? l10n.logout
                  : l10n.login,
              style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: auth.status == AuthStatus.authenticated
                ? null
                : Text(l10n.loginHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
            // go() لا push(): شوف نفس الملاحظة بـdashboard_screen.dart —
            // push() كان بيمنع الـredirect التلقائي من إخراج المستخدم
            // من شاشة الدخول بعد نجاح المصادقة.
            onTap: auth.status == AuthStatus.authenticated
                ? () => _logout(ref)
                : () => context.go('/auth'),
          ),
        ),
        // حذف الحساب شرط من آبل لأي تطبيق فيه تسجيل حساب
        // (App Store Review Guideline 5.1.1(v))، ولازم يكون داخل
        // التطبيق نفسه لا برابط لموقع خارجي.
        if (auth.status == AuthStatus.authenticated) ...[
          const SizedBox(height: 16),
          Card(
            color: AppTheme.dangerBgOn(brightness),
            shape: RoundedRectangleBorder(
              side: BorderSide(color: AppTheme.dangerBorderOn(brightness)),
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            ),
            child: ListTile(
              minVerticalPadding: 16,
              leading: CircleAvatar(
                backgroundColor: AppTheme.negativeOn(brightness),
                child: Icon(Icons.delete_forever_outlined, color: brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface),
              ),
              title: Text(
                l10n.deleteAccountPermanently,
                style: AppTheme.bodyStyle.copyWith(
                  color: AppTheme.negativeOn(brightness),
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(l10n.deleteAccountHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
              trailing: Icon(
                Icons.chevron_left_rounded,
                color: AppTheme.negativeOn(brightness),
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

  /// يبدّل وضع الحساب فوراً — بيانات الوضع الآخر (People أو Customers/
  /// Invoices) تبقى محفوظة بمكانها لأنها بمفاتيح SharedPreferences
  /// منفصلة تماماً، هذا فقط عَلَم "أي شاشات تُعرض" (شوف account_mode.dart).
  Future<void> _switchAccountMode(BuildContext context, WidgetRef ref, bool currentlyBusiness) async {
    final nextMode = currentlyBusiness ? AccountMode.individual : AccountMode.business;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(currentlyBusiness ? 'التحويل إلى حساب فردي' : 'التحويل إلى حساب منشأة'),
        content: const Text('تبقى بيانات المنشأة محفوظة — يمكنك التحويل مرة أخرى في أي وقت بلا فقدان أي شيء.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('تحويل')),
        ],
      ),
    ) ?? false;
    if (!confirmed) return;
    ref.read(accountModeProvider.notifier).state = nextMode;
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.setString(accountModeKey, nextMode.name);
    if (context.mounted) context.go('/home');
  }

  String _themeLabel(ThemeChoice choice, AppLocalizations l10n) =>
      switch (choice) {
        ThemeChoice.system => l10n.themeSystem,
        ThemeChoice.light => l10n.themeLight,
        ThemeChoice.dark => l10n.themeDark,
      };

  Widget _setting(
    Brightness brightness,
    IconData icon,
    String title,
    String subtitle, {
    Widget? trailing,
    VoidCallback? onTap,
  }) => ListTile(
    onTap: onTap,
    leading: Icon(icon, color: AppTheme.brassOn(brightness)),
    title: Text(title, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
    trailing: trailing ?? const Icon(Icons.chevron_left_rounded),
  );

  /// تأكيد الحذف بخطوتين: تحذير أول، وبعده كتابة كلمة «حذف» باليد.
  /// الحذف ما إله رجعة، والضغطة الواحدة بالغلط بتمسح كل بيانات المستخدم.
  Future<void> _confirmDeleteAccount(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final l10n = AppLocalizations.of(context);
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.deleteAccountTitle),
            content: Text(l10n.deleteAccountWarning),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppTheme.negativeOn(Theme.of(dialogContext).brightness)),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.continueAction),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !context.mounted) return;

    // عدّاد حيّ (أشخاص/حركات) لو متوفر أصلاً بالذاكرة بلا أي طلب جديد —
    // تفصيل تجميلي بالنص فقط، ولو غير متوفر نرجع لنص l10n الثابت.
    final people = ref.read(peopleControllerProvider).valueOrNull;
    final peopleCount = people?.length;
    final transactionsCount = people?.fold<int>(0, (sum, person) => sum + person.transactions.length);

    final typed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            final controller = TextEditingController();
            var canDelete = false;
            return StatefulBuilder(
              builder: (builderContext, setState) {
                final brightness = Theme.of(builderContext).brightness;
                return AlertDialog(
                  backgroundColor: AppTheme.cardBgOn(brightness),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                  content: SizedBox(
                    width: 318,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(color: AppTheme.negativeBgOn(brightness), shape: BoxShape.circle),
                            child: Icon(Icons.delete_forever, color: AppTheme.negativeOn(brightness), size: 26),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.finalConfirmationTitle,
                          textAlign: TextAlign.center,
                          style: AppTheme.sectionStyle.copyWith(color: AppTheme.negativeOn(brightness)),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          (peopleCount != null && transactionsCount != null)
                              ? 'سيُحذف $peopleCount شخصاً و$transactionsCount حركة ولا يمكن التراجع.'
                              : l10n.deleteAccountWarning,
                          textAlign: TextAlign.center,
                          style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness), fontSize: 13.5),
                        ),
                        const SizedBox(height: 16),
                        Text(l10n.typeDeleteToConfirm, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                        const SizedBox(height: 8),
                        TextField(
                          controller: controller,
                          autofocus: true,
                          textAlign: TextAlign.center,
                          decoration: InputDecoration(hintText: l10n.deleteConfirmationWord),
                          onChanged: (value) =>
                              setState(() => canDelete = value.trim() == l10n.deleteConfirmationWord),
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: canDelete ? AppTheme.negativeOn(brightness) : AppTheme.cardBorderOn(brightness),
                              foregroundColor: canDelete ? (brightness == Brightness.dark ? AppTheme.ink : AppTheme.whiteSurface) : AppTheme.textMutedOn(brightness),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: canDelete
                                ? () => Navigator.pop(dialogContext, true)
                                : null,
                            child: Text(l10n.deleteForever),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext, false),
                            child: Text(l10n.cancel),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ) ??
        false;
    if (!typed || !context.mounted) return;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Expanded(child: Text(l10n.deletingAccount)),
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
        SnackBar(content: Text(l10n.accountDeleted)),
      );
    } catch (error) {
      if (!context.mounted) return;
      Navigator.of(context).pop();
      final message = error is FormatException
          ? error.message
          : l10n.accountDeleteFailed;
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
        child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // بطاقة التصدير محايدة الحدود — عملية آمنة بلا أثر على البيانات الحالية.
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(border: Border.all(color: AppTheme.cardBorderOn(Theme.of(sheetContext).brightness)), borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
              child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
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
            ),
            // بطاقة الاستعادة بحدّ أحمر مميّز — عملية مدمّرة (بتستبدل كل البيانات الحالية).
            Container(
              decoration: BoxDecoration(border: Border.all(color: AppTheme.dangerBorderOn(Theme.of(sheetContext).brightness)), borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
              child: ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusCard)),
              leading: Icon(Icons.file_download_outlined, color: AppTheme.negativeOn(Theme.of(sheetContext).brightness)),
              title: Text(l10n.backupRestored, style: TextStyle(color: AppTheme.negativeOn(Theme.of(sheetContext).brightness))),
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
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusModal), side: BorderSide(color: AppTheme.dangerBorderOn(Theme.of(dialogContext).brightness))),
                        title: Text(l10n.backup),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (summary.exportedAt != null) ...[
                              Text(l10n.exportedAtLabel(formatDate(summary.exportedAt!))),
                              const SizedBox(height: 8),
                            ],
                            Text(l10n.peopleCountLabel(summary.peopleCount)),
                            Text(l10n.debtTransactionsCountLabel(summary.debtTransactionCount)),
                            Text(l10n.accountsCountLabel(summary.accountCount)),
                            Text(l10n.financeTransactionsCountLabel(summary.financeTransactionCount)),
                            const SizedBox(height: 12),
                            Text(l10n.backupReplaceWarning, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.bold)),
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
            ),
          ],
        ),
        ),
      ),
    );
  }
}
