import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/app_info.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/financial_platform.dart';
import 'animated_financial_platforms.dart';

/// شاشة بداية متحركة (~3 ثواني كحد أقصى) تحل محل الخلفية الساكنة —
/// بلا ما تلمس أي ثيم/تنقّل/مصادقة موجودة أصلاً. المسؤولية الوحيدة
/// هون: عرض هوية ذمّة + شريط منصّات مالية متحرك (زخرفي بحت)، بعدها
/// استدعاء [onFinished] مرة وحدة لينتقل الراوتر للوجهة الحالية
/// (onboarding/auth/home — القرار نفسه يضل بالكامل عند `app_router.dart`).
///
/// **ما بتنتظر 3 ثواني كاملة عنوة**: لو [minDuration] مرّ ولسه فيه شغل
/// تهيئة عالق، الشاشة بتضل عارضة الحركة (بلا تمديد قصدي)، لكن أول ما
/// [ready] يصير true وأقل مدة خلصت، بتنتقل فوراً — مو أبطأ من اللازم
/// ومو أسرع من قصة "شعور فاخر" اللي طلبها المستخدم.
class ThimmahSplashScreen extends StatefulWidget {
  const ThimmahSplashScreen({super.key, required this.onFinished, this.minDuration = const Duration(milliseconds: 3000), this.ready = true});

  /// بينادى مرة وحدة بالضبط لما الشاشة تخلص — المستدعي هو المسؤول عن
  /// التنقّل الفعلي (مثلاً `context.go(...)`).
  final VoidCallback onFinished;

  /// أقصى مدة العرض. القيمة الافتراضية 3 ثواني حسب طلب التصميم.
  final Duration minDuration;

  /// لو صار false، الشاشة ما بتستدعي [onFinished] لحد ما يصير true —
  /// يسمح لاستدعاء خارجي (تهيئة لسه ما خلصت) يمدد العرض شوي بلا ما
  /// يفرض انتظار ثابت. بالوضع الافتراضي (true) الشاشة بس بتعرض حركتها
  /// الزمنية العادية.
  final bool ready;

  @override
  State<ThimmahSplashScreen> createState() => _ThimmahSplashScreenState();
}

class _ThimmahSplashScreenState extends State<ThimmahSplashScreen> with TickerProviderStateMixin {
  // ── مراحل الخط الزمني (من نفس المواصفة) ────────────────────────────
  static const _logoInEnd = Duration(milliseconds: 500);
  static const _platformsStart = Duration(milliseconds: 400);
  static const _outroStart = Duration(milliseconds: 2400);
  static const _outroEnd = Duration(milliseconds: 3000);

  late final AnimationController _logoController;
  late final AnimationController _platformsController;
  late final AnimationController _outroController;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _platformsOpacity;
  late final Animation<Offset> _platformsSlide;
  late final Animation<double> _taglineOpacity;
  late final Animation<double> _brandOutroScale;

  bool _finished = false;

  /// مؤقتات المراحل — لازم تتلغى بـ`dispose`. فحص `mounted` جوا
  /// الـcallback ما بيكفي: المؤقت نفسه بيضل معلّق بعد ما تتهدم
  /// الشجرة (بيفشّل الاختبارات بـ'A Timer is still pending')، وبالإنتاج
  /// بيضل شغّال بعد ما يكون المستخدم انتقل لشاشة تانية.
  final _timers = <Timer>[];

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(vsync: this, duration: _logoInEnd)..forward();
    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeOut);
    _logoScale = Tween<double>(begin: 0.92, end: 1.0).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOutCubic));

    _platformsController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));
    _platformsOpacity = CurvedAnimation(parent: _platformsController, curve: Curves.easeOut);
    // إزاحة بالبكسل الفعلي (لا نسبة من ارتفاع الشاشة) — أبسط وأوضح
    // من الاعتماد على `MediaQuery` وقت الرسم.
    _platformsSlide = Tween<Offset>(begin: const Offset(0, 24), end: Offset.zero).animate(CurvedAnimation(parent: _platformsController, curve: Curves.easeOut));

    // الشعار الفرعي بيظهر مع النص الرئيسي بالنص التاني من حركة الدخول
    // (لا بمرحلة الخروج بس) — كان مخفي طول ~2.4 ثانية فكان يبين فراغ
    // كبير تحت "ذمّة" معظم مدة العرض.
    _taglineOpacity = CurvedAnimation(parent: _logoController, curve: const Interval(0.45, 1.0, curve: Curves.easeOut));

    _outroController = AnimationController(vsync: this, duration: _outroEnd - _outroStart);
    _brandOutroScale = Tween<double>(begin: 0.96, end: 1.0).animate(CurvedAnimation(parent: _outroController, curve: Curves.easeOutCubic));

    _timers.addAll([
      Timer(_platformsStart, () => _platformsController.forward()),
      Timer(_outroStart, () => _outroController.forward()),
      Timer(widget.minDuration, _maybeFinish),
    ]);
  }

  @override
  void didUpdateWidget(covariant ThimmahSplashScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ready && !oldWidget.ready) _maybeFinish();
  }

  void _maybeFinish() {
    if (_finished || !mounted) return;
    if (!widget.ready) {
      // لسه مش جاهز — بننتظر [didUpdateWidget] يستدعينا تاني لما `ready`
      // يصير true، بلا Timer إضافي.
      return;
    }
    _finished = true;
    // وقف حركة الصفوف قبل التنقّل: بلا هيك بتضل الـ`Ticker`s شغّالة
    // لحد ما تتهدم الشجرة، وبتمنع `pumpAndSettle` بالاختبارات من
    // الاستقرار إطلاقاً.
    setState(() {});
    widget.onFinished();
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    _logoController.dispose();
    _platformsController.dispose();
    _outroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // الخلفية بيضاء صراحة حسب طلب التصميم ("لو الحالي أبيض خليه
    // أبيض") — بدل الاعتماد على `screenBgOn` اللي بيصير غامق بالوضع
    // الداكن. شاشة البداية لحظة علامة تجارية قصيرة، مو شاشة عادية.
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppTheme.whiteSurface,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _outroController,
          builder: (context, child) {
            final outro = _outroController.value;
            return Column(
              children: [
                // مساحة الشعار العلوية بتنكمش تدريجياً بمرحلة الخروج،
                // فيصير الشعار (اللي لسه بأول الـColumn) يتمركز فعلياً
                // بمنتصف الشاشة أول ما صفوف الكبسولات تحته تختفي — إحساس
                // "صار هو محور التركيز" بلا أي تراكب مع الصفوف بأي لحظة.
                SizedBox(height: 40 + outro * 120),
                _brandMark(l10n),
                // `Center` جوا `Expanded` بيخلي كتلة الصفوف تتوسّط
                // المساحة الباقية بدل ما تلتصق فوق وتترك فراغ كبير تحت.
                Expanded(child: Center(child: _platformsArea(l10n))),
                // سطر المطوّر: يظهر بس بمرحلة الخروج الأخيرة (بعد 2.4
                // ثانية) وبحجم صغير باهت بأسفل الشاشة — حاضر بلا ما
                // يزاحم هوية ذمّة نفسها بأي لحظة.
                Opacity(
                  opacity: outro,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(
                      l10n.developedBy(appDeveloperName),
                      style: AppTheme.labelStyle.copyWith(color: AppTheme.textMuted.withValues(alpha: 0.7), fontSize: 11),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _brandMark(AppLocalizations l10n) => AnimatedBuilder(
    animation: Listenable.merge([_logoController, _outroController]),
    builder: (context, child) {
      final outro = _outroController.value;
      final scale = _logoScale.value + (outro * (_brandOutroScale.value - 1) * 0.5);
      return Opacity(
        opacity: _logoFade.value,
        child: Transform.scale(scale: scale, child: child),
      );
    },
    child: _BrandMark(taglineOpacity: _taglineOpacity, l10n: l10n),
  );

  // ── شريط المنصّات المتحرك: يملأ الباقي تحت الشعار، ويتلاشى/ينزلق
  // بعيداً بمرحلة الخروج (2.4–3.0 ثانية) ────────────────────────────
  Widget _platformsArea(AppLocalizations l10n) {
    final rows = buildSplashPlatformRows(l10n);
    return AnimatedBuilder(
      animation: Listenable.merge([_platformsController, _outroController]),
      builder: (context, child) {
        final outro = _outroController.value;
        return Opacity(
          opacity: _platformsOpacity.value * (1 - outro),
          child: Transform.translate(
            offset: _platformsSlide.value + Offset(0, outro * 40),
            child: child,
          ),
        );
      },
      child: SizedBox(
        width: double.infinity,
        height: 240,
        child: AnimatedFinancialPlatforms(
          animate: !_finished,
          rows: [
            PlatformRowSpec(platforms: rows[0], pixelsPerSecond: 28, reversed: false),
            PlatformRowSpec(platforms: rows[1], pixelsPerSecond: 34, reversed: true),
            PlatformRowSpec(platforms: rows[2], pixelsPerSecond: 24, reversed: false),
            PlatformRowSpec(platforms: rows[3], pixelsPerSecond: 31, reversed: true),
            PlatformRowSpec(platforms: rows[4], pixelsPerSecond: 26, reversed: false),
          ],
        ),
      ),
    );
  }
}

/// شعار التطبيق + الشعار الفرعي — الاسم والشعار الفرعي بيتبعوا لغة
/// الواجهة (ذمّتي / Thimmah)، والحرف بالمربّع بيتبعهم كمان حتى ما يصير
/// حرف عربي فوق اسم إنجليزي.
class _BrandMark extends StatelessWidget {
  const _BrandMark({required this.taglineOpacity, required this.l10n});

  final Animation<double> taglineOpacity;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final title = l10n.appTitle;
    // أول حرف من الاسم نفسه — بيضمن تطابق الحرف مع الاسم بأي لغة بلا
    // جدول حروف يدوي لكل لغة.
    final monogram = title.characters.first;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 76,
          height: 76,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: AppTheme.ink, borderRadius: BorderRadius.circular(AppTheme.radiusHero)),
          child: Text(monogram, style: AppTheme.titleStyle.copyWith(color: AppTheme.whiteSurface, fontSize: 36, height: 1)),
        ),
        const SizedBox(height: 18),
        Text(title, style: AppTheme.titleStyle.copyWith(color: AppTheme.inkText, fontSize: 34)),
        AnimatedBuilder(
          animation: taglineOpacity,
          builder: (context, child) => Opacity(
            opacity: taglineOpacity.value,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(l10n.splashTagline, style: AppTheme.bodyStyle.copyWith(color: AppTheme.textMuted, fontSize: 15), textAlign: TextAlign.center),
            ),
          ),
        ),
      ],
    );
  }
}
