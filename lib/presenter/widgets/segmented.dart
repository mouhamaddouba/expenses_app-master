import 'package:material_ui/material_ui.dart';

import '../motion/motion.dart';
import '../motion/widgets.dart';
import '../theme/app_theme.dart';
import '../theme/palette.dart';

/// A pill switch with a thumb that slides on a soft spring.
///
/// Give [position] (0..count-1, may be fractional) to have the thumb follow
/// something continuous, like a page being dragged.
class SegmentedPill extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.position,
    this.icons,
    this.height = 46,
  });

  final List<String> labels;
  final List<IconData>? icons;
  final int selected;
  final ValueChanged<int> onChanged;
  final double? position;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final n = labels.length;
    double x(double pos) => n == 1 ? 0 : -1 + 2 * pos / (n - 1);
    final thumb = FractionallySizedBox(
      widthFactor: 1 / n,
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: p.surfaceHigh,
          borderRadius: BorderRadius.circular(height),
          boxShadow: [BoxShadow(color: p.shadow, blurRadius: 12, offset: const Offset(0, 4))],
        ),
      ),
    );
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: p.line.withValues(alpha: p.isDark ? 0.6 : 0.5),
        borderRadius: BorderRadius.circular(height),
      ),
      child: Stack(
        children: [
          if (position != null)
            Align(alignment: AlignmentDirectional(x(position!), 0), child: thumb)
          else
            AnimatedAlign(
              duration: Motion.page,
              curve: SpringCurve(Motion.surface),
              alignment: AlignmentDirectional(x(selected.toDouble()), 0),
              child: thumb,
            ),
          Row(
            children: [
              for (var i = 0; i < n; i++)
                Expanded(
                  child: Pressable(
                    scale: 0.96,
                    onTap: () => onChanged(i),
                    child: Center(
                      child: Builder(builder: (context) {
                        final near = position == null
                            ? (i == selected ? 1.0 : 0.0)
                            : (1 - (position! - i).abs()).clamp(0.0, 1.0);
                        final color = Color.lerp(p.inkSoft, p.ink, near)!;
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (icons != null) ...[
                              Icon(icons![i], size: 17, color: Color.lerp(p.inkFaint, p.plum, near)),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(labels[i],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: Fonts.display,
                                    fontSize: 14,
                                    fontWeight: near > 0.5 ? FontWeight.w600 : FontWeight.w500,
                                    color: color,
                                  )),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
