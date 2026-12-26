import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../motion/widgets.dart';
import '../theme/app_theme.dart';
import '../theme/palette.dart';

/// The main button. While [loading] it folds into a round spinner.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    this.onTap,
    this.loading = false,
    this.icon,
    this.color,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final IconData? icon;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bg = color ?? p.plum;
    return LayoutBuilder(builder: (context, box) {
      final full = box.maxWidth.isFinite ? box.maxWidth : 320.0;
      return Center(
        child: Pressable(
          onTap: loading ? null : onTap,
          scale: 0.97,
          child: AnimatedContainer(
            duration: Motion.medium,
            curve: Motion.fluid,
            width: loading ? height : full,
            height: height,
            decoration: BoxDecoration(
              color: onTap == null && !loading ? bg.withValues(alpha: 0.4) : bg,
              borderRadius: BorderRadius.circular(height / 2),
              boxShadow: [
                BoxShadow(color: bg.withValues(alpha: 0.32), blurRadius: 24, spreadRadius: -8, offset: const Offset(0, 12)),
              ],
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: Motion.quick,
                child: loading
                    ? const SizedBox(
                        key: ValueKey('l'),
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      )
                    : FittedBox(
                        key: const ValueKey('t'),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
                            Text(label,
                                maxLines: 1,
                                style: const TextStyle(
                                    fontFamily: Fonts.display, fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      );
    });
  }
}

/// A quiet button with a tinted background.
class SoftButton extends StatelessWidget {
  const SoftButton({super.key, required this.label, this.onTap, this.icon, this.fg, this.bg, this.height = 52});

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final Color? fg;
  final Color? bg;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = fg ?? p.ink;
    return Pressable(
      onTap: onTap,
      scale: 0.97,
      child: Container(
        height: height,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: bg ?? p.line.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 19, color: color), const SizedBox(width: 8)],
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontFamily: Fonts.display, fontSize: 15, fontWeight: FontWeight.w500, color: color)),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round icon button on a soft disc.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({super.key, required this.icon, this.onTap, this.size = 44, this.fg, this.bg});

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? fg;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      scale: 0.9,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg ?? p.surface,
          shape: BoxShape.circle,
          border: Border.all(color: p.line),
        ),
        child: Icon(icon, size: size * 0.45, color: fg ?? p.ink),
      ),
    );
  }
}
