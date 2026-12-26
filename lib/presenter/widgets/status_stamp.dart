import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../theme/app_theme.dart';
import '../theme/palette.dart';

/// Colors and icon for a receipt status.
({Color fg, Color bg, IconData icon}) statusLook(Palette p, String status) => switch (status) {
      'accept' => (fg: p.accept, bg: p.acceptTint, icon: Icons.check_rounded),
      'reject' => (fg: p.reject, bg: p.rejectTint, icon: Icons.close_rounded),
      _ => (fg: p.waiting, bg: p.waitingTint, icon: Icons.schedule_rounded),
    };

/// A small pill: dot + status word.
class StatusPill extends StatelessWidget {
  const StatusPill(this.status, {super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final look = statusLook(p, status);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 380),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: look.bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(look.icon, size: 13, color: look.fg),
          const SizedBox(width: 4),
          Text(S.of(context).status(status),
              style: TextStyle(fontFamily: Fonts.body, fontSize: 12, fontWeight: FontWeight.w600, color: look.fg)),
        ],
      ),
    );
  }
}

/// A round ink stamp, like a hanko on paper, slightly turned.
class InkStamp extends StatelessWidget {
  const InkStamp({super.key, required this.status, this.size = 96, this.label});

  final String status;
  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final look = statusLook(p, status);
    return Transform.rotate(
      angle: -0.18,
      child: CustomPaint(
        painter: _StampPainter(look.fg),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(look.icon, color: look.fg, size: size * 0.3),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: size * 0.12),
                  child: FittedBox(
                    child: Text(label ?? S.of(context).status(status),
                        style: TextStyle(
                            fontFamily: Fonts.display, fontWeight: FontWeight.w600, fontSize: size * 0.15, color: look.fg)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  _StampPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = r * 0.07;
    canvas.drawCircle(c, r * 0.94, ring);
    canvas.drawCircle(c, r * 0.8, ring..strokeWidth = r * 0.025);
    // Little gaps in the ink, so it reads as stamped, not drawn.
    final gap = Paint()..color = color.withValues(alpha: 0.12);
    final rnd = math.Random(color.toARGB32());
    for (var i = 0; i < 18; i++) {
      final a = rnd.nextDouble() * math.pi * 2;
      final d = r * (0.3 + rnd.nextDouble() * 0.6);
      canvas.drawCircle(c + Offset(math.cos(a) * d, math.sin(a) * d), r * 0.03, gap);
    }
  }

  @override
  bool shouldRepaint(_StampPainter old) => old.color != color;
}
