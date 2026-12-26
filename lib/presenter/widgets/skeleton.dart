import 'package:material_ui/material_ui.dart';

import '../motion/widgets.dart';
import '../theme/palette.dart';

/// A calm placeholder block that breathes while data is on its way.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({super.key, this.width, required this.height, this.radius = 14});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Breathing(
      period: const Duration(milliseconds: 1300),
      builder: (context, t) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Color.lerp(p.line.withValues(alpha: 0.55), p.line, t),
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }
}
