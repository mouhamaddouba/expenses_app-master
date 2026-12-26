import 'package:material_ui/material_ui.dart';

import '../../../l10n/strings.dart';
import '../../../motion/motion.dart';
import '../../../motion/widgets.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/palette.dart';

/// The last twelve months as pills, newest first. The chosen one fills with
/// plum and slides itself into view.
class MonthStrip extends StatefulWidget {
  const MonthStrip({super.key, required this.month, required this.year, required this.onPick, required this.now});

  final int month;
  final int year;
  final DateTime now;
  final void Function(int month, int year) onPick;

  @override
  State<MonthStrip> createState() => _MonthStripState();
}

class _MonthStripState extends State<MonthStrip> {
  final _scroll = ScrollController();

  List<DateTime> get _months => [for (var i = 0; i < 12; i++) DateTime(widget.now.year, widget.now.month - i)];

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    return SizedBox(
      height: 42,
      child: ListView.separated(
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _months.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final d = _months[i];
          final selected = d.month == widget.month && d.year == widget.year;
          final label = d.year == widget.now.year ? s.month(d.month) : '${s.monthShort(d.month)} ${d.year}';
          return StaggerIn(
            index: i,
            axis: Axis.horizontal,
            offset: 18,
            child: Pressable(
              scale: 0.94,
              onTap: () {
                widget.onPick(d.month, d.year);
                final target = (i * 110.0 - 60).clamp(0.0, _scroll.position.maxScrollExtent);
                _scroll.animateTo(target, duration: Motion.page, curve: Motion.fluid);
              },
              child: AnimatedContainer(
                duration: Motion.medium,
                curve: Motion.fluid,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? p.plum : p.surface,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: selected ? p.plum : p.line),
                  boxShadow: selected
                      ? [BoxShadow(color: p.plum.withValues(alpha: 0.28), blurRadius: 14, offset: const Offset(0, 6))]
                      : const [],
                ),
                child: AnimatedDefaultTextStyle(
                  duration: Motion.medium,
                  style: TextStyle(
                    fontFamily: Fonts.display,
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? Colors.white : p.inkSoft,
                  ),
                  child: Text(label),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
