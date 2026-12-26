import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';

/// A two-part ring: [paid] in one color, [waiting] in another, drawn with a
/// fluid sweep every time the values change.
class RingGauge extends StatelessWidget {
  const RingGauge({
    super.key,
    required this.paid,
    required this.waiting,
    required this.paidColor,
    required this.waitingColor,
    required this.trackColor,
    this.size = 150,
    this.stroke = 14,
    this.child,
  });

  final int paid;
  final int waiting;
  final Color paidColor;
  final Color waitingColor;
  final Color trackColor;
  final double size;
  final double stroke;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final total = paid + waiting;
    final paidShare = total == 0 ? 0.0 : paid / total;
    final waitShare = total == 0 ? 0.0 : waiting / total;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1400),
      curve: Motion.fluid,
      builder: (context, intro, _) => TweenAnimationBuilder<Offset>(
        tween: Tween(end: Offset(paidShare, waitShare)),
        duration: Motion.slow,
        curve: Motion.fluid,
        builder: (context, v, _) => SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _RingPainter(
              paid: v.dx * intro,
              waiting: v.dy * intro,
              paidColor: paidColor,
              waitingColor: waitingColor,
              trackColor: trackColor,
              stroke: stroke,
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.paid,
    required this.waiting,
    required this.paidColor,
    required this.waitingColor,
    required this.trackColor,
    required this.stroke,
  });

  final double paid;
  final double waiting;
  final Color paidColor;
  final Color waitingColor;
  final Color trackColor;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.shortestSide / 2 - stroke / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, base..color = trackColor);
    const start = -math.pi / 2;
    const gap = 0.12;
    final full = math.pi * 2;
    if (waiting > 0.001) {
      final sweep = math.max(0.0, waiting * full - (paid > 0.001 ? gap : 0));
      canvas.drawArc(rect, start + paid * full + (paid > 0.001 ? gap / 2 : 0), sweep, false, base..color = waitingColor);
    }
    if (paid > 0.001) {
      final sweep = math.max(0.0, paid * full - (waiting > 0.001 ? gap : 0));
      canvas.drawArc(rect, start + (waiting > 0.001 ? gap / 2 : 0), sweep, false, base..color = paidColor);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.paid != paid || old.waiting != waiting || old.paidColor != paidColor || old.trackColor != trackColor;
}
