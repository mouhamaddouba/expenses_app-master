import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../theme/app_theme.dart';
import '../theme/palette.dart';

enum ToastTone { good, bad, info }

/// A frosted pill that slides down from the top, waits, then glides away.
void showToast(BuildContext context, String text, {ToastTone tone = ToastTone.info}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late OverlayEntry entry;
  entry = OverlayEntry(builder: (_) => _Toast(text: text, tone: tone, onDone: () => entry.remove()));
  overlay.insert(entry);
}

class _Toast extends StatefulWidget {
  const _Toast({required this.text, required this.tone, required this.onDone});

  final String text;
  final ToastTone tone;
  final VoidCallback onDone;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: Motion.page);

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    await _c.forward();
    await Future<void>.delayed(const Duration(milliseconds: 2200));
    if (!mounted) return;
    await _c.reverse();
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (icon, color) = switch (widget.tone) {
      ToastTone.good => (Icons.check_circle_rounded, p.accept),
      ToastTone.bad => (Icons.error_rounded, p.reject),
      ToastTone.info => (Icons.info_rounded, p.plum),
    };
    final top = MediaQuery.paddingOf(context).top + 10;
    return Positioned(
      top: top,
      left: 20,
      right: 20,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, child) {
            final t = Motion.fluid.transform(_c.value);
            return Opacity(
              opacity: _c.value.clamp(0, 1),
              child: Transform.translate(offset: Offset(0, -30 * (1 - t)), child: Transform.scale(scale: 0.94 + 0.06 * t, child: child)),
            );
          },
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: BoxDecoration(
                    color: p.surfaceHigh.withValues(alpha: 0.86),
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: p.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, color: color, size: 20),
                      const SizedBox(width: 10),
                      Flexible(
                        child: Text(widget.text,
                            style: TextStyle(fontFamily: Fonts.body, fontSize: 14, fontWeight: FontWeight.w500, color: p.ink)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
