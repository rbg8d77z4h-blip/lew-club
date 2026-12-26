import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/stock.dart';
import '../services/stock/indicators.dart';
import '../theme/app_theme.dart';

class CandleChart extends StatelessWidget {
  const CandleChart({super.key, required this.bars});

  final List<KlineBar> bars;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 180,
      width: double.infinity,
      child: CustomPaint(painter: _CandlePainter(bars)),
    );
  }
}

class _CandlePainter extends CustomPainter {
  _CandlePainter(this.bars);

  final List<KlineBar> bars;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;

    var maxHigh = bars.first.high;
    var minLow = bars.first.low;
    for (final b in bars) {
      if (b.high > maxHigh) maxHigh = b.high;
      if (b.low < minLow) minLow = b.low;
    }
    final range = maxHigh == minLow ? 1.0 : maxHigh - minLow;
    final slot = size.width / bars.length;
    final bodyWidth = slot * 0.6;

    final upPaint = Paint()..color = AppColors.up;
    final downPaint = Paint()..color = AppColors.down;

    for (var i = 0; i < bars.length; i++) {
      final b = bars[i];
      final x = slot * i + slot / 2;
      final yHigh = _y(b.high, minLow, range, size.height);
      final yLow = _y(b.low, minLow, range, size.height);
      final yOpen = _y(b.open, minLow, range, size.height);
      final yClose = _y(b.close, minLow, range, size.height);

      final paint = b.close >= b.open ? upPaint : downPaint;
      canvas.drawLine(Offset(x, yHigh), Offset(x, yLow), paint);

      final top = math.min(yOpen, yClose);
      final bodyH = math.max((yOpen - yClose).abs(), 1.0);
      canvas.drawRect(
        Rect.fromLTWH(x - bodyWidth / 2, top, bodyWidth, bodyH),
        paint,
      );
    }
  }

  double _y(double v, double minLow, double range, double height) =>
      (1 - (v - minLow) / range) * height;

  @override
  bool shouldRepaint(covariant _CandlePainter oldDelegate) =>
      oldDelegate.bars != bars;
}

class KdjChart extends StatelessWidget {
  const KdjChart({super.key, required this.result});

  final KdjResult result;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      width: double.infinity,
      child: CustomPaint(painter: _KdjPainter(result)),
    );
  }
}

class _KdjPainter extends CustomPainter {
  _KdjPainter(this.result);

  final KdjResult result;

  @override
  void paint(Canvas canvas, Size size) {
    if (result.isEmpty) return;

    const minV = 0.0;
    const maxV = 100.0;

    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.10)
      ..strokeWidth = 1;

    for (final level in const [20.0, 80.0]) {
      final y = _y(level, minV, maxV, size.height);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    _drawLine(canvas, size, result.k, AppColors.accent);
    _drawLine(canvas, size, result.d, AppColors.accentAlt);
    _drawLine(canvas, size, result.j, AppColors.warn);
  }

  void _drawLine(
    Canvas canvas,
    Size size,
    List<double> values,
    Color color,
  ) {
    if (values.isEmpty) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    final n = values.length;
    final path = Path();
    for (var i = 0; i < n; i++) {
      final x = n == 1 ? 0.0 : size.width * i / (n - 1);
      final v = values[i].clamp(0.0, 100.0).toDouble();
      final y = _y(v, 0.0, 100.0, size.height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, paint);
  }

  double _y(double v, double minV, double maxV, double height) =>
      (1 - (v - minV) / (maxV - minV)) * height;

  @override
  bool shouldRepaint(covariant _KdjPainter oldDelegate) =>
      oldDelegate.result != result;
}
