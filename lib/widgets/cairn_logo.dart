import 'package:material_ui/material_ui.dart';

import '../theme/cairn_colors.dart';

/// Stacked balanced-stone Cairn emblem matching the design system.
class CairnLogo extends StatelessWidget {
  const CairnLogo({
    super.key,
    this.size = 28,
    this.showGlow = false,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CairnLogoPainter(showGlow: showGlow),
      ),
    );
  }
}

class _CairnLogoPainter extends CustomPainter {
  const _CairnLogoPainter({required this.showGlow});

  final bool showGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    if (showGlow) {
      final glowPaint = Paint()
        ..color = CairnColors.primary.withValues(alpha: 0.16)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.35);
      canvas.drawCircle(Offset(cx, h * 0.45), w * 0.42, glowPaint);
    }

    // Bottom largest stone
    _drawOval(
      canvas,
      Rect.fromCenter(
        center: Offset(cx, h * 0.84),
        width: w * 0.96,
        height: h * 0.28,
      ),
      CairnColors.stoneBottom,
    );

    // Second stone
    _drawOval(
      canvas,
      Rect.fromCenter(
        center: Offset(cx, h * 0.59),
        width: w * 0.66,
        height: h * 0.24,
      ),
      CairnColors.stoneLowerMid,
    );

    // Third stone
    _drawOval(
      canvas,
      Rect.fromCenter(
        center: Offset(cx, h * 0.36),
        width: w * 0.44,
        height: h * 0.20,
      ),
      CairnColors.stoneUpperMid,
    );

    // Top pebble
    _drawOval(
      canvas,
      Rect.fromCenter(
        center: Offset(cx, h * 0.16),
        width: w * 0.20,
        height: h * 0.16,
      ),
      CairnColors.stoneTop,
    );
  }

  void _drawOval(Canvas canvas, Rect rect, Color color) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawOval(rect, paint);
  }

  @override
  bool shouldRepaint(covariant _CairnLogoPainter oldDelegate) =>
      oldDelegate.showGlow != showGlow;
}

/// Crisp 4-point AI sparkle icon seen across Cairn AI labels and cards.
class CairnSparkleIcon extends StatelessWidget {
  const CairnSparkleIcon({
    super.key,
    this.size = 18,
    this.color = CairnColors.primary,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _SparklePainter(color)),
    );
  }
}

class _SparklePainter extends CustomPainter {
  const _SparklePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.width * 0.085).clamp(1.2, 2.0)
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    final cx = size.width * 0.44;
    final cy = size.height * 0.54;
    final r = size.width * 0.36;

    final path = Path()
      ..moveTo(cx, cy - r)
      ..quadraticBezierTo(cx, cy, cx + r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy + r)
      ..quadraticBezierTo(cx, cy, cx - r, cy)
      ..quadraticBezierTo(cx, cy, cx, cy - r)
      ..close();
    canvas.drawPath(path, paint);

    // Small accent plus/sparkle at top right
    final sx = size.width * 0.80;
    final sy = size.height * 0.20;
    final sr = size.width * 0.11;
    canvas.drawLine(Offset(sx - sr, sy), Offset(sx + sr, sy), paint);
    canvas.drawLine(Offset(sx, sy - sr), Offset(sx, sy + sr), paint);
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.color != color;
}
