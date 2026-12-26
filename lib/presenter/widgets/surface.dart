import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// The one card shape of the app: warm surface, hairline edge, soft shadow.
class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.radius = 26,
    this.color,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.line.withValues(alpha: p.isDark ? 0.9 : 0.7)),
        boxShadow: elevated
            ? [BoxShadow(color: p.shadow, blurRadius: 30, spreadRadius: -12, offset: const Offset(0, 14))]
            : null,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
