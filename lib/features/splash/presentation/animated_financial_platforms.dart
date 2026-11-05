import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/theme/app_theme.dart';
import '../domain/financial_platform.dart';

/// إعدادات صف واحد: محتوى ثابت + سرعة واتجاه حركة مستقلَّين عن باقي
/// الصفوف — هيك كل صف بيعطي إحساس "شريط منفصل" لا نسخة متزامنة عن جاره.
@immutable
class PlatformRowSpec {
  const PlatformRowSpec({
    required this.platforms,
    required this.pixelsPerSecond,
    required this.reversed,
  });

  final List<FinancialPlatform> platforms;

  /// سرعة الانزلاق بالبكسل/الثانية — قيمة موجبة دايماً، الاتجاه الفعلي
  /// بيتحدد بـ[reversed].
  final double pixelsPerSecond;

  /// true يعني الصف بيتحرك بعكس اتجاه الصف الافتراضي (يسار المحتوى، لا
  /// يمين المستخدم) — منفصل تماماً عن اتجاه اللغة (RTL/LTR)، حتى تبقى
  /// حركة الصفوف نفسها بكل اللغات ولا تنعكس شعارات الأيقونات صدفة.
  final bool reversed;
}

/// شريط أفقي واحد بيمرّر مجموعة كبسولات بلا توقف وبلا "قفزة" عند
/// الالتفاف — يرسم نسختين متتاليتين من نفس المحتوى ويزحف بعرض نسخة
/// وحدة بالضبط قبل ما يلف لصفر، فبصرياً ما في أي انقطاع أو قفزة محسوسة.
class _MarqueeRow extends StatefulWidget {
  const _MarqueeRow({required this.spec, required this.animate});

  final PlatformRowSpec spec;

  /// false بيوقف الـ`Ticker` — الصفوف ما بتضل تدور بعد ما تخلص شاشة
  /// البداية. بلا هاد الشريط بيضل شغّال للأبد: بيحرق فريمات وبطارية
  /// بلا فايدة، وبيمنع `pumpAndSettle` بالاختبارات من الاستقرار أبداً.
  final bool animate;

  @override
  State<_MarqueeRow> createState() => _MarqueeRowState();
}

class _MarqueeRowState extends State<_MarqueeRow> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _offset = 0;
  double _cycleWidth = 0;
  Duration _lastElapsed = Duration.zero;
  final _frameNotifier = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    if (widget.animate) _ticker.start();
  }

  @override
  void didUpdateWidget(covariant _MarqueeRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.animate == oldWidget.animate) return;
    if (widget.animate) {
      // `_lastElapsed` لازم يتصفّر: `Ticker` بيبلش من صفر كل مرة،
      // فلو تركناه بقيمته القديمة أول فريم بيعطي dt سالب كبير.
      _lastElapsed = Duration.zero;
      _ticker.start();
    } else if (_ticker.isActive) {
      _ticker.stop();
    }
  }

  void _onTick(Duration elapsed) {
    if (_cycleWidth <= 0) {
      _lastElapsed = elapsed;
      return;
    }
    final dt = (elapsed - _lastElapsed).inMicroseconds / Duration.microsecondsPerSecond;
    _lastElapsed = elapsed;
    if (dt <= 0) return;
    _offset += widget.spec.pixelsPerSecond * dt;
    if (_offset >= _cycleWidth) _offset -= _cycleWidth;
    _frameNotifier.value++;
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frameNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final row = _CapsuleRowContent(platforms: widget.spec.platforms, brightness: brightness);
    // `ClipRect` يقصّ أي زيادة برة عرض الصف، و`OverflowBox` بـ
    // `maxWidth: infinity` بيسمح للـRow الداخلي ياخد عرضه الطبيعي
    // الكامل (نسختين من الكبسولات، أعرض بكتير من عرض الشاشة).
    //
    // **ليش `OverflowBox` بالذات**: `Align` لحالها بتحدد نقطة الالتصاق
    // بس ما بتفكّ قيد `w<=parentWidth`، فالـRow (`RenderFlex`) كان يرمي
    // overflow error. و`UnconstrainedBox` بتفكّ القيد فعلاً بس بتضل
    // هي نفسها (`RenderConstraintsTransformBox`) ترمي نفس التحذير لما
    // الطفل يتجاوز القيد الداخل. `OverflowBox` هي الوحيدة اللي بتمرّر
    // قيد غير محدود بلا أي assert — بالضبط المطلوب لشريط متحرك مقصوص.
    return AnimatedBuilder(
      animation: _frameNotifier,
      builder: (context, child) => ClipRect(
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          maxWidth: double.infinity,
          child: Transform.translate(
            offset: Offset(widget.spec.reversed ? _offset - _cycleWidth : -_offset, 0),
            child: child,
          ),
        ),
      ),
      child: _MeasuredRow(
        onWidthKnown: (width) {
          if (width > 0 && width != _cycleWidth) {
            // بيصير بس أول قياس أو لو تبدّل حجم الشاشة — ما بيعيد
            // بناء كل فريم.
            setState(() => _cycleWidth = width);
          }
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [row, row],
        ),
      ),
    );
  }
}

/// بيقيس عرض المحتوى (نسخة وحدة) مرة وحدة بعد أول فريم عشان نعرف طول
/// دورة اللف الكاملة — بلا هيك ما منقدر نحسب متى نلف الإزاحة لصفر.
class _MeasuredRow extends StatefulWidget {
  const _MeasuredRow({required this.child, required this.onWidthKnown});

  final Widget child;
  final ValueChanged<double> onWidthKnown;

  @override
  State<_MeasuredRow> createState() => _MeasuredRowState();
}

class _MeasuredRowState extends State<_MeasuredRow> {
  final _key = GlobalKey();

  @override
  void didUpdateWidget(covariant _MeasuredRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    // العرض المقاس هون هو لنسختين من المحتوى (row: [row, row])، فطول
    // دورة اللف الكاملة هو نصف هالعرض بالضبط.
    widget.onWidthKnown(box.size.width / 2);
  }

  @override
  Widget build(BuildContext context) => KeyedSubtree(key: _key, child: widget.child);
}

class _CapsuleRowContent extends StatelessWidget {
  const _CapsuleRowContent({required this.platforms, required this.brightness});

  final List<FinancialPlatform> platforms;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    textDirection: TextDirection.ltr,
    children: [
      for (final platform in platforms) Padding(padding: const EdgeInsets.symmetric(horizontal: 6), child: _PlatformCapsule(platform: platform, brightness: brightness)),
      const SizedBox(width: 6),
    ],
  );
}

class _PlatformCapsule extends StatelessWidget {
  const _PlatformCapsule({required this.platform, required this.brightness});

  final FinancialPlatform platform;
  final Brightness brightness;

  @override
  Widget build(BuildContext context) => Container(
    height: 54,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: AppTheme.whiteSurface,
      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      border: Border.all(color: AppTheme.borderPill),
      boxShadow: const [BoxShadow(color: Color(0x14281F14), blurRadius: 10, offset: Offset(0, 4))],
    ),
    // ترتيب الاسم/الأيقونة جوا الكبسولة بيتبع اتجاه اللغة (الاسم أولاً
    // من جهة البداية) — بعكس اتجاه حركة الصف نفسه اللي بيضل ثابت
    // بكل اللغات. الأيقونات نفسها ما بتنعكس، بس مكانها بينقلب.
    child: Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: Directionality.of(context),
      children: [
        Text(platform.name, style: AppTheme.bodyStyle.copyWith(color: AppTheme.inkText, fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(width: 8),
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: AppTheme.proBg, shape: BoxShape.circle),
          child: Icon(platform.icon, size: 18, color: AppTheme.brass),
        ),
      ],
    ),
  );
}

/// الودجت القابل لإعادة الاستعمال: يرسم عدة صفوف أفقية متحركة بسرعات
/// واتجاهات مختلفة، مع تلاشي تدريجي على الحواف اليمين/الشمال بدل قصّ
/// حاد. معزول تماماً عن منطق التوقيت بشاشة البداية — ما بيعرف شو مدة
/// ظهوره ولا متى لازم يختفي، هاد مسؤولية الشاشة الأم.
class AnimatedFinancialPlatforms extends StatelessWidget {
  const AnimatedFinancialPlatforms({super.key, required this.rows, this.animate = true});

  final List<PlatformRowSpec> rows;

  /// false بيوقف حركة كل الصفوف (شوف [_MarqueeRow.animate]).
  final bool animate;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final rowCount = rows.length;
      final contentHeight = constraints.maxHeight > 0 ? constraints.maxHeight : 240.0;
      final rowHeight = contentHeight / rowCount;
      return ShaderMask(
        // تدرّج أعرض (18% من كل جهة) — التدرّج الضيّق (8%) كان بيخلي
        // الكبسولات تنقطع فجأة عند الحافة بدل ما تذوب فيها.
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
          stops: [0.0, 0.18, 0.82, 1.0],
        ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: Column(
          mainAxisSize: MainAxisSize.max,
          children: [
            for (final spec in rows)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: SizedBox(
                    height: rowHeight - 8,
                    child: _MarqueeRow(spec: spec, animate: animate),
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}
