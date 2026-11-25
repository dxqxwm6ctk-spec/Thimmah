import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart' show DashedRoundedBorder;

/// شاشة تسجيل الدخول — Google وApple حصراً، بلا بريد إلكتروني/كلمة مرور
/// ولا رقم هاتف (لا آلية Firebase Phone Auth أصلاً بهالتطبيق، فالتصميم
/// اقتصر على المزوّدين الجاهزين فقط).
///
/// **قرار مقصود**: التطبيق ما بيحتاج نظام حسابات خاص فيه — الهوية
/// بالكامل عند مزوّدين خارجيين موثوقين (Google/Apple)، فأبسط وأأمن
/// من إدارة كلمات مرور. Apple يظهر بس على iOS (شرط آبل نفسها لأي
/// تطبيق فيه Google Sign-In)، وبيسبق Google بالترتيب (نفس تصميم D18).
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  AppLocalizations get l10n => AppLocalizations.of(context);

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authControllerProvider);
    final busy = state.status == AuthStatus.loading;
    final showApple = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    // خلفية الشاشة كلّها لازم تتبع السطوع الفعلي مباشرة — لا `heroSurfaceOn`
    // (تلك مقصودة معكوسة لبطاقات ملخّص *داخل* شاشة، مو للشاشة نفسها).
    // استعمالها هون كان يعرض شاشة فاتحة بالوضع الداكن والعكس بالصح.
    // `ink` (#1E1B17) مطابقة بالضبط لخلفية D18a بالتصميم — لا
    // `darkScreenBg` (#14120E) الأغمق المستعمل بباقي شاشات التطبيق.
    final muted = isDark ? AppTheme.darkCardMutedLight : AppTheme.textSecondary;
    return Scaffold(
      backgroundColor: isDark ? AppTheme.ink : AppTheme.paper,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Center(
              child: _LogoWithOrbit(brightness: brightness),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showApple) ...[
                    _providerButton(
                      onPressed: busy ? null : _appleLogin,
                      label: l10n.continueWithApple,
                      icon: Icons.apple,
                      filled: isDark,
                      brightness: brightness,
                    ),
                    const SizedBox(height: 10),
                    _providerButton(
                      onPressed: busy ? null : _googleLogin,
                      label: l10n.continueWithGoogle,
                      icon: Icons.g_mobiledata_rounded,
                      filled: !isDark,
                      brightness: brightness,
                    ),
                  ] else
                    _providerButton(
                      onPressed: busy ? null : _googleLogin,
                      label: l10n.continueWithGoogle,
                      icon: Icons.g_mobiledata_rounded,
                      filled: !isDark,
                      brightness: brightness,
                    ),
                  if (state.error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      state.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.negativeOn(brightness)),
                    ),
                  ],
                  if (busy) ...[
                    const SizedBox(height: 18),
                    Center(child: CircularProgressIndicator(color: AppTheme.brassOn(brightness))),
                  ],
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(child: Divider(color: muted.withValues(alpha: .3))),
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Text(l10n.orSeparator, style: AppTheme.labelStyle.copyWith(fontSize: 12, color: muted))),
                    Expanded(child: Divider(color: muted.withValues(alpha: .3))),
                  ]),
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      onPressed: busy ? null : _continueAsGuest,
                      style: TextButton.styleFrom(foregroundColor: AppTheme.brassOn(brightness)),
                      child: Text(l10n.continueWithoutAccount, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.guestDataNote,
                    textAlign: TextAlign.center,
                    style: AppTheme.labelStyle.copyWith(fontSize: 11, color: muted),
                  ),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _providerButton({required VoidCallback? onPressed, required String label, required IconData icon, required bool filled, required Brightness brightness}) {
    final isDark = brightness == Brightness.dark;
    // ألوان مباشرة غير معكوسة — نفس تصحيح خلفية الشاشة والشعار: زر
    // Apple الممتلئ أبيض بالداكن (يبرز على الخلفية الغامقة) وأسود
    // بالفاتح، وزر Google المحدَّد بالعكس تماماً.
    final onSurface = isDark ? AppTheme.paper : AppTheme.inkText;
    final surface = isDark ? AppTheme.ink : AppTheme.paper;
    final muted = isDark ? AppTheme.darkCardMutedLight : AppTheme.textSecondary;
    final bg = filled ? onSurface : Colors.transparent;
    final fg = filled ? surface : onSurface;
    return SizedBox(
      height: 54,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          side: filled ? BorderSide.none : BorderSide(color: muted.withValues(alpha: .4)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTheme.radiusButton)),
        ),
      ),
    );
  }

  // ما منستدعي context.go('/home') هون يدوياً بعد النجاح — الراوتر
  // (app_router.dart) عنده redirect بيراقب authControllerProvider
  // ويرجّع null طول ما الحالة loading، وينقل لـ/home تلقائياً بس
  // توصل لـauthenticated فعلياً. نداء يدوي هون كان بيتسابق مع هالـredirect
  // (خصوصاً بتسجيل Google/Apple اللي authStateChanges بتنطلق فيه فوراً)
  // وممكن يدخل المستخدم عالتطبيق قبل ما تخلص إعادة بناء شجرة المزوّدات
  // بشكل كامل — نفس عطل "بيدخل دغري قبل ما تكمل العملية".
  void _continueAsGuest() {
    // حفظ وضع الضيف محلياً حتى ما يسأله كل مرة
    ref.read(sharedPreferencesProvider).setBool('guest_mode', true);
    ref.read(guestModeProvider.notifier).state = true;
    context.go('/home');
  }

  Future<void> _googleLogin() async {
    try {
      await ref.read(authControllerProvider.notifier).loginWithGoogle();
    } on FormatException catch (error) {
      _show(error.message);
    }
  }

  Future<void> _appleLogin() async {
    try {
      await ref.read(authControllerProvider.notifier).loginWithApple();
    } on FormatException catch (error) {
      _show(error.message);
    }
  }

  void _show(String message) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    }
  }
}

/// الشعار («أنا وأنت» — دائرتان متشابكتان، نفس أيقونة التطبيق) بحلقة
/// من 8 رقاقات زخرفية دوّارة حواليه — نفس رقاقات تصميم D18 بالضبط
/// (مقصوصة كصور PNG حقيقية من `signin-light.png`، لا أيقونات Material
/// تقريبية). الألوان مطابقة بالوضعين فبلا حاجة لنسخة منفصلة للداكن.
class _LogoWithOrbit extends StatelessWidget {
  const _LogoWithOrbit({required this.brightness});
  final Brightness brightness;

  static const _tileAssets = [
    'assets/images/auth_orbit/tile_1.png',
    'assets/images/auth_orbit/tile_2.png',
    'assets/images/auth_orbit/tile_3.png',
    'assets/images/auth_orbit/tile_4.png',
    'assets/images/auth_orbit/tile_5.png',
    'assets/images/auth_orbit/tile_6.png',
    'assets/images/auth_orbit/tile_7.png',
    'assets/images/auth_orbit/tile_8.png',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = brightness == Brightness.dark;
    // ألوان مباشرة غير معكوسة (لا `heroOnSurfaceOn`/`heroMutedOn`) —
    // نفس سبب تصحيح خلفية الشاشة: هاي الدوال معكوسة لبطاقات *داخل*
    // شاشة، مو للشاشة نفسها.
    final onSurface = isDark ? AppTheme.paper : AppTheme.inkText;
    final muted = isDark ? AppTheme.darkCardMutedLight : AppTheme.textSecondary;
    const orbitSize = 230.0;
    const ringSize = 156.0;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      // الحلقة والشعار طبقة مستقلة بحجمها الخاص — بلا أي عنصر تاني
      // بنفس الـStack، حتى ما يصير تراكب مع النص تحتها.
      SizedBox(
        width: orbitSize,
        height: orbitSize,
        child: Stack(alignment: Alignment.center, children: [
          // خط الحلقة المنقّط الفعلي — دائرة بحدّ متقطّع حقيقي (لا خط
          // متصل)، مطابق للتصميم. `DashedRoundedBorder` مبني لمستطيلات
          // بزوايا مدوّرة أصلاً، فنصف قطر كبير جداً بيحوّلها لدائرة.
          DashedRoundedBorder(
            color: muted.withValues(alpha: .35),
            radius: ringSize / 2,
            strokeWidth: 1,
            dashWidth: 4,
            gapWidth: 4,
            child: SizedBox(width: ringSize, height: ringSize),
          ),
          for (final (index, asset) in _tileAssets.indexed)
            Builder(builder: (context) {
              // زاوية البداية من الأعلى (لا اليمين)، حتى تطابق ترتيب
              // الرقاقات الثماني بالتصميم.
              final angle = (index / _tileAssets.length) * 2 * math.pi - math.pi / 2;
              final radius = ringSize / 2;
              final dx = radius * math.cos(angle);
              final dy = radius * math.sin(angle);
              return Positioned(
                left: orbitSize / 2 + dx - 25,
                top: orbitSize / 2 + dy - 25,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), boxShadow: AppTheme.cardShadowOn(brightness)),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(asset, fit: BoxFit.cover),
                ),
              );
            }),
          // الشعار نفسه — دائرة مليئة ودائرة بحدّ متراكبتان («أنا وأنت»).
          SizedBox(
            width: 92,
            height: 56,
            child: Stack(children: [
              Container(width: 56, height: 56, decoration: BoxDecoration(shape: BoxShape.circle, color: onSurface)),
              PositionedDirectional(
                start: 36,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppTheme.brassOn(brightness), width: 7)),
                ),
              ),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 22),
      Text(AppLocalizations.of(context).appTitle, style: AppTheme.titleStyle.copyWith(fontSize: 32, color: onSurface)),
      const SizedBox(height: 6),
      Text(AppLocalizations.of(context).authTagline, textAlign: TextAlign.center, style: AppTheme.labelStyle.copyWith(fontSize: 14, color: muted)),
    ]);
  }
}
