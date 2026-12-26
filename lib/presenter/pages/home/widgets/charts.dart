import 'dart:math' as math;

import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/strings.dart';
import '../../../motion/motion.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/palette.dart';
import 'category.dart';

/// Money claimed per week of the month (rejected receipts left out). Bars
/// grow one after another, and the busiest week wears saffron.
class WeekBars extends StatelessWidget {
  const WeekBars({super.key, required this.receipts, required this.month, required this.year});

  final List<ReceiptEntity> receipts;
  final int month;
  final int year;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final days = DateTime(year, month + 1, 0).day;
    final weeks = (days / 7).ceil();
    final sums = List<int>.filled(weeks, 0);
    for (final r in receipts) {
      if (r.status == 'reject') continue;
      final d = r.dateTime;
      if (d == null || d.month != month) continue;
      sums[math.min((d.day - 1) ~/ 7, weeks - 1)] += r.amount;
    }
    final top = sums.fold(0, math.max);
    return SizedBox(
      height: 178,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < weeks; i++)
            Expanded(
              child: TweenAnimationBuilder<double>(
                key: ValueKey('$year-$month-$i-${sums[i]}'),
                tween: Tween(begin: 0, end: top == 0 ? 0 : sums[i] / top),
                duration: Duration(milliseconds: 900 + i * 90),
                curve: Interval(i * 0.06, 1, curve: Motion.fluid),
                builder: (context, v, _) {
                  final peak = sums[i] == top && top > 0;
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Opacity(
                        opacity: (v * 1.4).clamp(0, 1),
                        child: FittedBox(
                          child: Text(sums[i] == 0 ? '–' : yen(sums[i]),
                              textDirection: TextDirection.ltr,
                              style: T.small(p).copyWith(color: peak ? p.ink : p.inkFaint, fontWeight: FontWeight.w600)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 8 + 102 * v,
                        margin: const EdgeInsets.symmetric(horizontal: 7),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: peak
                                ? [p.saffron, p.saffron.withValues(alpha: 0.7)]
                                : [p.plum.withValues(alpha: 0.78), p.plum.withValues(alpha: 0.42)],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(s.week(i + 1), style: T.small(p)),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Where the month's money went, as one stacked bar plus a row per category.
class CategoryBreakdown extends StatelessWidget {
  const CategoryBreakdown({super.key, required this.receipts});

  final List<ReceiptEntity> receipts;

  static bool canShow(List<ReceiptEntity> receipts) => receipts.any((r) => r.type.isNotEmpty && r.status != 'reject');

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final sums = <String, int>{};
    for (final r in receipts) {
      if (r.status == 'reject') continue;
      final key = categoryKeys.contains(r.type) ? r.type : 'other';
      sums[key] = (sums[key] ?? 0) + r.amount;
    }
    final total = sums.values.fold(0, (a, b) => a + b);
    final rows = sums.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    if (total == 0) return const SizedBox.shrink();
    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1200),
          curve: Motion.fluid,
          builder: (context, t, _) => ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: SizedBox(
              height: 14,
              child: Row(
                children: [
                  for (final e in rows)
                    Expanded(
                      flex: math.max(1, (e.value * 1000 / total * t).round()),
                      child: Container(
                        margin: const EdgeInsetsDirectional.only(end: 2),
                        color: categoryColor(p, e.key),
                      ),
                    ),
                  Expanded(flex: math.max(1, ((1 - t) * 1000).round()), child: ColoredBox(color: p.line)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        for (final e in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: categoryColor(p, e.key).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(categoryIcon(e.key), size: 16, color: categoryColor(p, e.key)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(s.category(e.key), style: T.body(p).copyWith(fontSize: 14))),
                Text('${(e.value * 100 / total).round()}%', style: T.small(p)),
                const SizedBox(width: 12),
                SizedBox(
                  width: 82,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(yen(e.value), textDirection: TextDirection.ltr, style: T.number(p, size: 14)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
