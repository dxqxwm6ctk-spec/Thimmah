import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_page.dart';

/// صف واحد بمخطط أعمدة أفقي — نفس فكرة `_bar` بشاشة الإحصائيات، معمَّم
/// هون حتى تستعمله أي شاشة مالية بدل تكرار نفس الودجت.
class HorizontalBarRow extends StatelessWidget {
  const HorizontalBarRow({super.key, required this.label, required this.value, required this.total, required this.color});
  final String label;
  final double value;
  final double total;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text(label, overflow: TextOverflow.ellipsis, style: AppTheme.bodyStyle)),
          Text(formatMoney(value), style: AppTheme.bodyStyle.copyWith(color: color, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 6),
        LinearProgressIndicator(value: total <= 0 ? 0 : (value / total).clamp(0, 1), minHeight: 9, borderRadius: BorderRadius.circular(8), color: color, backgroundColor: color.withValues(alpha: .12)),
      ],
    ),
  );
}

/// خط بسيط لتتبّع قيمة عبر الزمن (مثل صافي المركز المالي شهرياً) —
/// مرسوم يدوياً بـCustomPainter بلا أي مكتبة رسوم بيانية خارجية.
class TrendLineChart extends StatelessWidget {
  const TrendLineChart({super.key, required this.points, this.height = 140, this.color = AppTheme.neutral});
  final List<double> points;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      final brightness = Theme.of(context).brightness;
      return SizedBox(height: height, child: Center(child: Text('لا توجد بيانات كافية لعرض الاتجاه بعد', style: AppTheme.labelStyle.copyWith(color: AppTheme.textMutedOn(brightness)))));
    }
    final brightness = Theme.of(context).brightness;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _TrendLinePainter(points: points, color: color, zeroLineColor: AppTheme.cardBorderOn(brightness))),
    );
  }
}

class _TrendLinePainter extends CustomPainter {
  _TrendLinePainter({required this.points, required this.color, required this.zeroLineColor});
  final List<double> points;
  final Color color;
  final Color zeroLineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final minValue = points.reduce((a, b) => a < b ? a : b);
    final maxValue = points.reduce((a, b) => a > b ? a : b);
    final range = (maxValue - minValue).abs() < 0.01 ? 1.0 : maxValue - minValue;

    final zeroLineY = size.height - ((0 - minValue) / range) * size.height;
    if (minValue < 0 && maxValue > 0) {
      final zeroPaint = Paint()..color = zeroLineColor..strokeWidth = 1;
      canvas.drawLine(Offset(0, zeroLineY.clamp(0, size.height)), Offset(size.width, zeroLineY.clamp(0, size.height)), zeroPaint);
    }

    final stepX = size.width / (points.length - 1);
    final path = Path();
    final fillPath = Path();
    for (var i = 0; i < points.length; i++) {
      final x = stepX * i;
      final normalized = (points[i] - minValue) / range;
      final y = size.height - normalized * size.height;
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, Paint()..color = color.withValues(alpha: .12)..style = PaintingStyle.fill);
    canvas.drawPath(path, Paint()..color = color..strokeWidth = 2.5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round..strokeJoin = StrokeJoin.round);

    final lastX = stepX * (points.length - 1);
    final lastY = size.height - ((points.last - minValue) / range) * size.height;
    canvas.drawCircle(Offset(lastX, lastY), 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TrendLinePainter oldDelegate) => oldDelegate.points != points || oldDelegate.color != color || oldDelegate.zeroLineColor != zeroLineColor;
}
