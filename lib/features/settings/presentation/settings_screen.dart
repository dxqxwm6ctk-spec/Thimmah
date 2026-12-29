import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/ads/ads_service.dart';
import '../../../core/app_info.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/auth/account_deletion_service.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/security/app_lock_gate.dart';
import '../../../core/settings/account_mode.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/backup/backup_service.dart';
import '../../../core/sync/storage_location_setting.dart';
import '../../../l10n/app_localizations.dart';
import '../../../shared/widgets/account_avatar.dart';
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
    final isAuthenticated = auth.status == AuthStatus.authenticated;
    final accountMode = ref.watch(accountModeProvider);
    final isBusiness = accountMode == AccountMode.business;
    final company = ref.watch(companyControllerProvider).valueOrNull;
    final ads = ref.watch(adsServiceProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      children: [
        Text(l10n.settings, style: AppTheme.titleStyle),
        const SizedBox(height: 20),

        // ── بطاقة حالة الحساب — سطح حبر داكن بزرّين، لا سطر عادي وسطر
        // دخول/خروج منفصلين. توضّح فوراً وين محفوظة بياناتك (16a).
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppTheme.heroSurfaceOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              isAuthenticated
                  ? AccountAvatar(photoUrl: auth.user?.photoURL, fallbackLabel: accountLabel)
                  : CircleAvatar(radius: 24, backgroundColor: AppTheme.heroMutedOn(brightness).withValues(alpha: .2), child: Icon(Icons.person_outline, color: AppTheme.heroOnSurfaceOn(brightness))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(isAuthenticated ? l10n.registeredAccount : l10n.guestAccountTitle, style: AppTheme.bodyStyle.copyWith(color: AppTheme.heroOnSurfaceOn(brightness), fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(isAuthenticated ? accountLabel : l10n.loginHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.heroMutedOn(brightness), fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
            ]),
            const SizedBox(height: 14),
            if (isAuthenticated)
              SizedBox(width: double.infinity, child: OutlinedButton(onPressed: () => _logout(ref), style: OutlinedButton.styleFrom(foregroundColor: AppTheme.heroOnSurfaceOn(brightness), side: BorderSide(color: AppTheme.heroMutedOn(brightness).withValues(alpha: .4))), child: Text(l10n.logout)))
            else
              Row(children: [
                Expanded(child: FilledButton(onPressed: () => context.go('/auth'), style: FilledButton.styleFrom(backgroundColor: AppTheme.heroOnSurfaceOn(brightness), foregroundColor: AppTheme.heroSurfaceOn(brightness)), child: Text(l10n.createAccountAction))),
                const SizedBox(width: 8),
                Expanded(child: OutlinedButton(onPressed: () => context.go('/auth'), style: OutlinedButton.styleFrom(foregroundColor: AppTheme.heroOnSurfaceOn(brightness), side: BorderSide(color: AppTheme.heroMutedOn(brightness).withValues(alpha: .4))), child: Text(l10n.login))),
              ]),
          ]),
        ),
        const SizedBox(height: 20),

        // ── المنشأة (الوضع التجاري فقط) ────────────────────────────
        if (isBusiness) ...[
          _sectionLabel(l10n.sectionBusiness, brightness),
          Card(
            child: Column(children: [
              ListTile(
                onTap: () => context.push('/business/company-profile'),
                leading: Icon(Icons.storefront_outlined, color: AppTheme.brassOn(brightness)),
                title: Text(company?.name ?? l10n.companyProfile, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w700)),
                subtitle: Text(company?.taxId == null ? l10n.addTaxId : l10n.taxIdLabel(company!.taxId!), style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                trailing: const Icon(Icons.chevron_left_rounded),
              ),
              _setting(brightness, Icons.groups_outlined, l10n.teamAndPermissions, l10n.comingSoon, onTap: () => context.push('/business/team')),
              _setting(brightness, Icons.percent_rounded, l10n.taxAndCurrency, company == null ? '' : '${company.currency} • ${(company.salesTaxRate * 100).toStringAsFixed(0)}%', onTap: () => context.push('/business/company-profile')),
              _setting(brightness, Icons.tag_rounded, l10n.invoiceNumbering, company == null ? 'INV-0001' : company.formatInvoiceNumber(company.nextInvoiceNumber), enabled: false),
            ]),
          ),
          const SizedBox(height: 20),
        ],

        // ── 1. الحساب ──────────────────────────────────────────────
        _sectionLabel(l10n.sectionAccount, brightness),
        Card(
          child: Column(children: [
            _setting(brightness, Icons.badge_outlined, l10n.profile, l10n.profileHint, onTap: () => context.push('/profile')),
            _setting(brightness, isBusiness ? Icons.person_outline : Icons.storefront_outlined, l10n.accountTypeSetting, isBusiness ? l10n.accountTypeBusinessHint : l10n.accountTypePersonalHint,
              trailing: Text(isBusiness ? l10n.accountTypeBusiness : l10n.accountTypePersonal, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimaryOn(brightness))),
              onTap: () => _switchAccountMode(context, ref, isBusiness),
            ),
          ]),
        ),
        const SizedBox(height: 20),

        // ── 2. الأمان والخصوصية ────────────────────────────────────
        _sectionLabel(l10n.sectionSecurity, brightness),
        Card(
          child: Column(children: [
            _setting(brightness, Icons.visibility_off_outlined, l10n.privateModeSetting, l10n.privateModeHint,
              trailing: Switch(value: settings.hideAmounts, onChanged: (value) => ref.read(settingsControllerProvider.notifier).setHideAmounts(value)),
            ),
            _setting(brightness, Icons.fingerprint_rounded, l10n.appLockSetting, biometricAvailable ? l10n.appLockOnHint : l10n.biometricLockUnavailable,
              trailing: Switch(value: settings.biometricLockEnabled && biometricAvailable, onChanged: biometricAvailable ? (value) => ref.read(settingsControllerProvider.notifier).setBiometricLockEnabled(value) : null),
            ),
            _setting(brightness, Icons.timer_outlined, l10n.autoLockSetting, _autoLockLabel(l10n, settings.autoLockDelay),
              enabled: settings.biometricLockEnabled && biometricAvailable,
              onTap: settings.biometricLockEnabled && biometricAvailable ? () => _pickAutoLockDelay(context, ref, settings.autoLockDelay) : null,
            ),
          ]),
        ),
        const SizedBox(height: 20),

        // ── 3. الإشعارات ───────────────────────────────────────────
        _sectionLabel(l10n.sectionNotifications, brightness),
        Card(
          child: Column(children: [
            _setting(brightness, Icons.notifications_none_rounded, l10n.remindersSetting, l10n.remindersHint, trailing: Text(l10n.enabledLabel, style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600))),
            if (isAuthenticated) _setting(brightness, Icons.group_outlined, l10n.sharedDebtTitle, l10n.sharedDebtHint, onTap: () => context.push('/shared-debts')),
          ]),
        ),
        const SizedBox(height: 20),

        // ── 4. التفضيلات ───────────────────────────────────────────
        _sectionLabel(l10n.sectionPreferences, brightness),
        Card(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(children: [
                Icon(Icons.contrast_rounded, color: AppTheme.brassOn(brightness)),
                const SizedBox(width: 14),
                Expanded(child: Text(l10n.darkMode, style: AppTheme.bodyStyle.copyWith(fontWeight: FontWeight.w600))),
                _themeSegmented(brightness, l10n, settings.themeChoice, ref),
              ]),
            ),
            Divider(height: 1, color: AppTheme.cardBorderOn(brightness)),
            _setting(brightness, Icons.language_outlined, l10n.language, settings.languageCode == 'ar' ? l10n.arabic : l10n.english,
              trailing: DropdownButton<String>(
                value: settings.languageCode,
                underline: const SizedBox.shrink(),
                items: [DropdownMenuItem(value: 'ar', child: Text(l10n.arabic)), DropdownMenuItem(value: 'en', child: Text(l10n.english))],
                onChanged: (value) { if (value != null) ref.read(settingsControllerProvider.notifier).setLanguage(value); },
              ),
            ),
            _setting(brightness, Icons.payments_outlined, l10n.defaultCurrencySetting, l10n.defaultCurrencyHint, trailing: Text('د.أ', style: AppTheme.labelStyle.copyWith(fontWeight: FontWeight.w600)), enabled: false),
          ]),
        ),
        const SizedBox(height: 20),

        // ── 5. البيانات ────────────────────────────────────────────
        _sectionLabel(l10n.sectionData, brightness),
        Card(
          child: Column(children: [
            _setting(brightness, Icons.cloud_sync_outlined, l10n.backupAndRestoreSetting, l10n.backupHint, onTap: () => _backupMenu(context, ref)),
            _setting(brightness, Icons.history_rounded, l10n.editHistorySetting, l10n.auditHistorySubtitle, onTap: () => context.push('/audit-history')),
          ]),
        ),
        if (isAuthenticated) ...[
          const SizedBox(height: 12),
          const StorageLocationCard(),
        ],
        const SizedBox(height: 20),

        // ── 6. الدعم ───────────────────────────────────────────────
        _sectionLabel(l10n.sectionSupport, brightness),
        Card(
          child: Column(children: [
            _setting(brightness, Icons.help_outline_rounded, l10n.helpAndSupportSetting, '', onTap: () => _openExternal(context, supportHelpUrl)),
            _setting(brightness, Icons.shield_outlined, l10n.privacyAndTermsSetting, '', onTap: () => _openExternal(context, supportPrivacyUrl)),
            // لازم بس وين القانون بيفرضه (الاتحاد الأوروبي مثلاً).
            if (ads != null)
              ValueListenableBuilder(
                valueListenable: ads.privacyOptionsRequired,
                builder: (context, required, _) => required
                    ? _setting(brightness, Icons.ads_click_rounded, l10n.adPrivacyOptions, '', onTap: ads.showPrivacyOptions)
                    : const SizedBox.shrink(),
              ),
          ]),
        ),
        const SizedBox(height: 16),
        Center(
          child: Column(children: [
            Text(l10n.aboutVersionLine(appVersionLabel), style: AppTheme.labelStyle.copyWith(fontSize: 12, color: AppTheme.textMutedOn(brightness))),
            const SizedBox(height: 2),
            Text(l10n.aboutCopyright('${DateTime.now().year}', appDeveloperName), style: AppTheme.labelStyle.copyWith(fontSize: 11, color: AppTheme.textMutedOn(brightness))),
          ]),
        ),

        // ── منطقة الخطر — آخر شي بالصفحة، معزولة بعنوان خاص ────
        // حذف الحساب شرط من آبل لأي تطبيق فيه تسجيل حساب
        // (App Store Review Guideline 5.1.1(v))، ولازم يكون داخل
        // التطبيق نفسه لا برابط لموقع خارجي. مكانه بالآخر مقصود:
        // إجراء ما إله رجعة ما بيصير يكون بين إعدادات عادية.
        if (isAuthenticated) ...[
          const SizedBox(height: 28),
          _sectionLabel(l10n.sectionDangerZone, brightness, color: AppTheme.negativeOn(brightness)),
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
                style: AppTheme.bodyStyle.copyWith(color: AppTheme.negativeOn(brightness), fontWeight: FontWeight.w700),
              ),
              subtitle: Text(l10n.deleteAccountHint, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
              trailing: Icon(Icons.chevron_left_rounded, color: AppTheme.negativeOn(brightness)),
              onTap: () => _confirmDeleteAccount(context, ref),
            ),
          ),
        ],
      ],
    );
  }

  /// مفتاح ثلاثي (تلقائي/فاتح/داكن) بدل قائمة منسدلة — نفس النمط
  /// المعتمد بشرائح التقسيم بباقي الشاشات (16b).
  Widget _themeSegmented(Brightness brightness, AppLocalizations l10n, ThemeChoice current, WidgetRef ref) {
    final options = [(ThemeChoice.system, l10n.themeSystem), (ThemeChoice.light, l10n.themeLight), (ThemeChoice.dark, l10n.themeDark)];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: brightness == Brightness.dark ? AppTheme.darkCardHairline : AppTheme.dividerLight, borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (final (choice, label) in options)
          GestureDetector(
            onTap: () => ref.read(settingsControllerProvider.notifier).setTheme(choice),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(color: current == choice ? AppTheme.cardBgOn(brightness) : Colors.transparent, borderRadius: BorderRadius.circular(8), boxShadow: current == choice ? AppTheme.cardShadowOn(brightness) : null),
              child: Text(label, style: AppTheme.labelStyle.copyWith(fontSize: 12, fontWeight: current == choice ? FontWeight.w600 : FontWeight.w500, color: current == choice ? AppTheme.textPrimaryOn(brightness) : AppTheme.textMutedOn(brightness))),
            ),
          ),
      ]),
    );
  }

  /// عنوان مجموعة فوق كل بطاقة — بيقسّم الصفحة لأقسام مفهومة بدل
  /// كومة بطاقات بلا سياق.
  Widget _sectionLabel(String text, Brightness brightness, {Color? color}) => Padding(
    padding: const EdgeInsets.only(right: 4, left: 4, bottom: 8),
    child: Text(
      text,
      style: AppTheme.labelStyle.copyWith(
        color: color ?? AppTheme.textMutedOn(brightness),
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    ),
  );

  /// يفتح رابط دعم خارجي (موقع الدعم الثابت) بمتصفح الجهاز.
  Future<void> _openExternal(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppLocalizations.of(context).couldNotOpenLink)));
    }
  }

  Future<void> _logout(WidgetRef ref) async {
    await ref.read(authControllerProvider.notifier).logout();
  }

  /// يبدّل وضع الحساب فوراً — بيانات الوضع الآخر (People أو Customers/
  /// Invoices) تبقى محفوظة بمكانها لأنها بمفاتيح SharedPreferences
  /// منفصلة تماماً، هذا فقط عَلَم "أي شاشات تُعرض" (شوف account_mode.dart).
  Future<void> _switchAccountMode(BuildContext context, WidgetRef ref, bool currentlyBusiness) async {
    final nextMode = currentlyBusiness ? AccountMode.individual : AccountMode.business;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(currentlyBusiness ? l10n.switchToIndividualTitle : l10n.switchToBusinessTitle),
        content: Text(l10n.switchModeKeepsData),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(l10n.switchAction)),
        ],
      ),
    ) ?? false;
    if (!confirmed) return;
    ref.read(accountModeProvider.notifier).state = nextMode;
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.setString(accountModeKey, nextMode.name);
    if (context.mounted) context.go('/home');
  }

  /// [enabled] false = ميزة لسه ما انبنت: العنصر بيضل ظاهر (حتى يعرف
  /// المستخدم إنها جاية) بس باهت وبلا سهم وبلا استجابة للضغط — بدل
  /// عنصر بيبين قابل للضغط وما بيصير شي لما تضغطه.
  Widget _setting(
    Brightness brightness,
    IconData icon,
    String title,
    String subtitle, {
    Widget? trailing,
    VoidCallback? onTap,
    bool enabled = true,
  }) {
    final muted = AppTheme.textMutedOn(brightness);
    return ListTile(
      enabled: enabled,
      onTap: onTap,
      leading: Icon(icon, color: enabled ? AppTheme.brassOn(brightness) : muted.withValues(alpha: 0.5)),
      title: Text(
        title,
        style: AppTheme.bodyStyle.copyWith(
          fontWeight: FontWeight.w600,
          color: enabled ? null : muted,
        ),
      ),
      subtitle: Text(subtitle, style: AppTheme.labelStyle.copyWith(color: muted)),
      trailing: enabled ? (trailing ?? const Icon(Icons.chevron_left_rounded)) : trailing,
    );
  }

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
                              ? l10n.deleteCountsWarning('$peopleCount', '$transactionsCount')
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
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) {
        nav.pop();
      }
      context.go('/auth');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.accountDeleted)),
      );
    } catch (error) {
      if (!context.mounted) return;
      final nav = Navigator.of(context, rootNavigator: true);
      if (nav.canPop()) {
        nav.pop();
      }
      final message = error is FormatException
          ? error.message
          : l10n.accountDeleteFailed;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  String _autoLockLabel(AppLocalizations l10n, AutoLockDelay delay) => switch (delay) {
        AutoLockDelay.immediate => l10n.autoLockImmediate,
        AutoLockDelay.oneMinute => l10n.autoLockOneMinute,
        AutoLockDelay.fiveMinutes => l10n.autoLockFiveMinutes,
        AutoLockDelay.fifteenMinutes => l10n.autoLockFifteenMinutes,
      };

  /// ورقة اختيار مدة السماح — صف نصّي بعلامة ✓ للمختار حالياً، نفس
  /// أسلوب `_backupMenu` (قائمة بطاقات بلا حوار منبثق).
  Future<void> _pickAutoLockDelay(BuildContext context, WidgetRef ref, AutoLockDelay current) async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final delay in AutoLockDelay.values)
                ListTile(
                  title: Text(_autoLockLabel(l10n, delay)),
                  trailing: delay == current ? const Icon(Icons.check_rounded) : null,
                  onTap: () {
                    ref.read(settingsControllerProvider.notifier).setAutoLockDelay(delay);
                    Navigator.pop(sheetContext);
                  },
                ),
            ],
          ),
        ),
      ),
    );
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
