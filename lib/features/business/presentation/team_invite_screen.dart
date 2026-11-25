import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_theme.dart';
import '../../onboarding/presentation/onboarding_screen.dart';

/// "الخطوة 3 من 3" — دعوة الفريق. **حسب النطاق المطلوب هذه الدفعة،
/// دعوة الفريق واجهة فقط بلا أي عمل حقيقي خلفها** (لا إرسال بريد، لا
/// قائمة أعضاء وهمية تتصرّف كأنها تعمل). الضغط على "دعوة" أو إرسال
/// البريد يعرض "قريباً" فقط. تُستعمل أيضاً من الإعدادات (`fromOnboarding:
/// false`) بعرض نفس الحالة الصادقة "أنت المالك الوحيد الآن".
class TeamInviteScreen extends ConsumerStatefulWidget {
  const TeamInviteScreen({super.key, this.fromOnboarding = true});
  final bool fromOnboarding;

  @override
  ConsumerState<TeamInviteScreen> createState() => _TeamInviteScreenState();
}

class _TeamInviteScreenState extends ConsumerState<TeamInviteScreen> {
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final body = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.fromOnboarding) ...[
          Text('الخطوة 3 من 3', style: AppTheme.eyebrowStyle.copyWith(color: AppTheme.brassOn(brightness))),
          const SizedBox(height: 12),
        ],
        Text('ادعُ فريقك', style: AppTheme.titleStyle.copyWith(fontSize: 26)),
        const SizedBox(height: 6),
        Text('الفريق قريباً — أنت المالك الوحيد الآن.', style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppTheme.proBgOn(brightness), borderRadius: BorderRadius.circular(AppTheme.radiusCard), border: Border.all(color: AppTheme.proBorderOn(brightness))),
          child: Row(children: [
            Icon(Icons.groups_outlined, color: AppTheme.brassOn(brightness)),
            const SizedBox(width: 12),
            Expanded(child: Text('دعوة أعضاء الفريق وتحديد صلاحياتهم قادمة قريباً. حالياً أنت المستخدم الوحيد على حساب المنشأة.', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))),
          ]),
        ),
        const SizedBox(height: 20),
        Text('بريد إلكتروني (تجربة الواجهة فقط)', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))),
        const SizedBox(height: 6),
        TextField(controller: _emailController, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'name@company.com')),
        const SizedBox(height: 12),
        OutlinedButton.icon(onPressed: () => _comingSoon(context), icon: const Icon(Icons.mail_outline_rounded), label: const Text('إرسال دعوة')),
        const SizedBox(height: 28),
        if (widget.fromOnboarding)
          FilledButton(
            onPressed: () => _finish(context),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: AppTheme.heroSurfaceOn(brightness),
              foregroundColor: AppTheme.heroOnSurfaceOn(brightness),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusButton)),
            ),
            child: const Text('إنهاء'),
          )
        else
          Center(child: TextButton(onPressed: () => context.pop(), child: const Text('رجوع'))),
      ]),
    );

    if (!widget.fromOnboarding) {
      return Scaffold(appBar: AppBar(title: const Text('الفريق والصلاحيات')), body: body);
    }
    return Scaffold(
      backgroundColor: AppTheme.screenBgOn(brightness),
      body: SafeArea(
        child: Column(children: [
          Expanded(child: body),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Center(child: TextButton(onPressed: () => _finish(context), child: const Text('لاحقاً'))),
          ),
        ]),
      ),
    );
  }

  void _comingSoon(BuildContext context) => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('قريباً')));

  Future<void> _finish(BuildContext context) async {
    // نفس منطق `_finish` بـonboarding_screen.dart الأصلية: نحدّث
    // الحالة بالذاكرة فوراً (يشغّل refreshListenable بـapp_router.dart)
    // قبل الانتقال، حتى الـredirect ما يرجّعنا لخطوة اختيار نوع الحساب.
    ref.read(hasSeenOnboardingProvider.notifier).state = true;
    final preferences = ref.read(sharedPreferencesProvider);
    await preferences.setBool(onboardingSeenKey, true);
    if (context.mounted) context.go('/auth');
  }
}
