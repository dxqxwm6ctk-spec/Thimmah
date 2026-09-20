import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.title, required this.subtitle, required this.child, this.actions = const []});
  final String title;
  final String subtitle;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness))), const SizedBox(height: 2), Text(subtitle, style: AppTheme.titleStyle)])),
            ...actions,
          ]),
        ),
        Expanded(child: child),
      ]);
  }
}

String formatMoney(double value, {bool signed = false, bool hide = false}) {
  if (hide) return '••••';
  final prefix = signed && value > 0 ? '+' : '';
  return '$prefix${value.toStringAsFixed(2)} د.أ';
}

String formatDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';

/// حدّ متقطّع (dashed) بلون النحاس — الاتفاقية البصرية لأزرار "إضافة"
/// الثانوية بكل الشاشات (حسابات، فئات، قوالب...). Flutter ما عنده حدّ
/// متقطّع جاهز بدون حزمة خارجية، فهاد أخف تطبيق ممكن بـCustomPainter.
class DashedRoundedBorder extends StatelessWidget {
  const DashedRoundedBorder({super.key, required this.child, required this.color, this.radius = 14, this.strokeWidth = 1.4, this.dashWidth = 5, this.gapWidth = 4});
  final Widget child;
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashWidth;
  final double gapWidth;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedRRectPainter(color: color, radius: radius, strokeWidth: strokeWidth, dashWidth: dashWidth, gapWidth: gapWidth),
    child: child,
  );
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({required this.color, required this.radius, required this.strokeWidth, required this.dashWidth, required this.gapWidth});
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dashWidth;
  final double gapWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashWidth;
        canvas.drawPath(metric.extractPath(distance, next.clamp(0, metric.length)), paint);
        distance = next + gapWidth;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) => oldDelegate.color != color || oldDelegate.radius != radius;
}

/// أسماء الأشهر بالعامية الشامية (متل ما بالتصميم) — بدل الأسلوب
/// الخليجي (يناير، فبراير...).
const _months = ['كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول'];
