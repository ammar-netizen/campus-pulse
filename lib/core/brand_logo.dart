import 'package:flutter/material.dart';
import 'theme.dart';

class CampusPulseLogo extends StatelessWidget {
  final double size;
  final bool inverted;

  const CampusPulseLogo({
    super.key,
    this.size = 48,
    this.inverted = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = inverted ? AppColors.white : AppColors.primary;
    final lineColor = inverted ? AppColors.primary : AppColors.white;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * 0.24),
        border: inverted
            ? null
            : Border.all(color: AppColors.gold.withOpacity(0.45), width: 1.2),
      ),
      child: CustomPaint(
        painter: _PulseLogoPainter(
          lineColor: lineColor,
          accentColor: AppColors.gold,
        ),
      ),
    );
  }
}

class _PulseLogoPainter extends CustomPainter {
  final Color lineColor;
  final Color accentColor;

  _PulseLogoPainter({required this.lineColor, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final strokeWidth = (w * 0.085).clamp(2.2, 8.0);
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Clean heartbeat / campus pulse waveform
    final path = Path()
      ..moveTo(w * 0.16, h * 0.56)
      ..lineTo(w * 0.32, h * 0.56)
      ..lineTo(w * 0.42, h * 0.26)
      ..lineTo(w * 0.54, h * 0.72)
      ..lineTo(w * 0.65, h * 0.44)
      ..lineTo(w * 0.72, h * 0.56)
      ..lineTo(w * 0.84, h * 0.56);

    canvas.drawPath(path, linePaint);

    // Gold dot accent at the peak of the pulse
    final dotPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.42, h * 0.24), w * 0.068, dotPaint);
  }

  @override
  bool shouldRepaint(covariant _PulseLogoPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor ||
      oldDelegate.accentColor != accentColor;
}
