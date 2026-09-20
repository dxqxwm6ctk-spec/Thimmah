import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings/account_mode.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_theme.dart';

/// "الخطوة 1 من 3" — أول شاشة بتدفق الترحيب لمستخدم جديد بحت (بلا علم
/// `hasSeenOnboardingProvider` مسبقاً). تختار بين وضع فردي (الافتراضي
/// المُختار مسبقاً) ووضع منشأة — لا تظهر أبداً لمستخدم onboarded مسبقاً؛
/// هذولاك بيضلوا بوضع فردي تلقائياً ويقدروا يبدّلوا لاحقاً من الإعدادات.
class AccountTypeScreen extends ConsumerStatefulWidget {
  const AccountTypeScreen({super.key});
  @override
  ConsumerState<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends ConsumerState<AccountTypeScreen> {
  AccountMode _selected = AccountMode.individual;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('الخطوة 1 من 3', style: AppTheme.eyebrowStyle.copyWith(color: AppTheme.brassOn(brightness))),
                const SizedBox(height: 12),
                Text('كيف ستستخدم ذمّة؟', style: AppTheme.titleStyle.copyWith(fontSize: 28, color: AppTheme.textPrimaryOn(brightness))),
                const SizedBox(height: 8),
                Text('يمكنك تغيير هذا لاحقاً من الإعدادات.', style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
                const SizedBox(height: 24),
                _modeCard(
                  brightness: brightness,
                  mode: AccountMode.individual,
                  icon: Icons.person_outline_rounded,
                  iconBg: AppTheme.cardBorderOn(brightness),
                  iconColor: AppTheme.textMutedOn(brightness),
                  title: 'حساب فردي',
                  description: 'لتتبّع مصاريفك، والديون بينك وبين من تعرف — سلفة، حصّة إيجار، قرض.',
                  tags: const ['الناس', 'المصاريف', 'الميزانيات'],
                  tagColor: AppTheme.textMutedOn(brightness),
                  tagBg: AppTheme.cardBorderOn(brightness),
                ),
                const SizedBox(height: 14),
                _modeCard(
                  brightness: brightness,
                  mode: AccountMode.business,
                  icon: Icons.storefront_outlined,
                  iconBg: brightness == Brightness.dark ? AppTheme.darkProBg : AppTheme.proBg,
                  iconColor: AppTheme.brassOn(brightness),
                  title: 'حساب منشأة',
                  description: 'لإدارة ذمم العملاء والموردين، والفواتير الضريبية، وفريق العمل.',
                  tags: const ['العملاء والموردون', 'فواتير ضريبية', 'فريق وصلاحيات'],
                  tagColor: AppTheme.brassOn(brightness),
                  tagBg: brightness == Brightness.dark ? AppTheme.darkProBg : AppTheme.proBg,
                ),
                const SizedBox(height: 12),
              ]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: FilledButton(
              onPressed: _continue,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: AppTheme.heroSurfaceOn(brightness),
                foregroundColor: AppTheme.heroOnSurfaceOn(brightness),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusButton)),
              ),
              child: const Text('متابعة'),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _modeCard({
    required Brightness brightness,
    required AccountMode mode,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String description,
    required List<String> tags,
    required Color tagColor,
    required Color tagBg,
  }) {
    final selected = _selected == mode;
    return InkWell(
      onTap: () => setState(() => _selected = mode),
      borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppTheme.cardBgOn(brightness),
          borderRadius: BorderRadius.circular(AppTheme.radiusCardLarge),
          border: Border.all(color: selected ? AppTheme.brassOn(brightness) : AppTheme.cardBorderOn(brightness), width: selected ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(AppTheme.radiusInput)), child: Icon(icon, color: iconColor, size: 22)),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: AppTheme.sectionStyle.copyWith(color: AppTheme.textPrimaryOn(brightness)))),
            Icon(selected ? Icons.check_circle_rounded : Icons.radio_button_unchecked, color: selected ? AppTheme.brassOn(brightness) : AppTheme.iconInactive),
          ]),
          const SizedBox(height: 10),
          Text(description, style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness), fontSize: 13.5)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: tags.map((tag) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: tagBg, borderRadius: BorderRadius.circular(AppTheme.radiusPill)),
            child: Text(tag, style: AppTheme.labelStyle.copyWith(color: tagColor, fontSize: 11)),
          )).toList()),
        ]),
      ),
    );
  }

  Future<void> _continue() async {
    ref.read(accountModeProvider.notifier).state = _selected;
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.setString(accountModeKey, _selected.name);
    if (!mounted) return;
    if (_selected == AccountMode.individual) {
      context.go('/onboarding');
    } else {
      context.go('/onboarding/company-profile');
    }
  }
}
