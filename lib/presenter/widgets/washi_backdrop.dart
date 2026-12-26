import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../motion/widgets.dart';
import '../theme/palette.dart';

/// Soft overlapping washes of plum and saffron that drift very slowly, like
/// ink spreading in wet paper. Purely decorative.
class WashiBackdrop extends StatelessWidget {
  const WashiBackdrop({super.key, this.height = 360});

  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Breathing(
      period: const Duration(seconds: 7),
      builder: (context, t) => CustomPaint(
        size: Size(double.infinity, height),
        painter: _WashPainter(p, t),
      ),
    );
  }
}

class _WashPainter extends CustomPainter {
  _WashPainter(this.p, this.t);

  final Palette p;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    void blob(Offset c, double r, Color color, double alpha) {
      final paint = Paint()
        ..shader = RadialGradient(colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: c, radius: r));
      canvas.drawCircle(c, r, paint);
    }

    final w = size.width;
    final h = size.height;
    final a = t * math.pi * 2;
    blob(Offset(w * (0.82 + 0.03 * math.sin(a)), h * 0.18), w * 0.62, p.plum, p.isDark ? 0.38 : 0.26);
    blob(Offset(w * (0.12 + 0.04 * math.cos(a)), h * (0.36 + 0.03 * math.sin(a))), w * 0.48, p.saffron, p.isDark ? 0.22 : 0.24);
    blob(Offset(w * 0.5, h * (0.02 + 0.02 * math.cos(a))), w * 0.4, p.plumDeep, p.isDark ? 0.3 : 0.14);

    // Faint paper fibers.
    final fiber = Paint()
      ..color = p.ink.withValues(alpha: p.isDark ? 0.05 : 0.035)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final rnd = math.Random(11);
    for (var i = 0; i < 40; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h;
      final path = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(x + 14, y + rnd.nextDouble() * 10 - 5, x + 24 + rnd.nextDouble() * 20, y + rnd.nextDouble() * 8 - 4);
      canvas.drawPath(path, fiber);
    }
  }

  @override
  bool shouldRepaint(_WashPainter old) => old.t != t || old.p != p;
}
