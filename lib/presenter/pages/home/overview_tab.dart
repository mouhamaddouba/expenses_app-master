import 'dart:async';

import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../blocs/month/month_bloc.dart';
import '../../l10n/strings.dart';
import '../../motion/motion.dart';
import '../../motion/widgets.dart';
import '../../theme/app_theme.dart';
import '../../theme/palette.dart';
import '../../widgets/ring_gauge.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/status_stamp.dart';
import '../../widgets/surface.dart';
import 'receipts_tab.dart';
import 'widgets/charts.dart';
import 'widgets/receipt_tile.dart';

/// "This month": the ledger card, status tiles, the month's rhythm, where
/// the money went and the latest receipts.
class OverviewTab extends StatelessWidget {
  const OverviewTab({super.key, required this.onOpenReceipts, required this.onOpenReceipt, required this.bottomInset});

  final void Function(String? status) onOpenReceipts;
  final void Function(ReceiptEntity receipt, String heroPrefix) onOpenReceipt;
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonthBloc, MonthState>(
      builder: (context, state) {
        final p = context.palette;
        final s = S.of(context);
        final Widget body;
        if (state.data == null && state.status == MonthStatus.failure) {
          body = LoadError(key: const ValueKey('err'), state: state);
        } else if (state.data == null) {
          body = const _OverviewSkeleton(key: ValueKey('sk'));
        } else {
          final e = state.data!.employee;
          final receipts = state.receipts;
          body = ListView(
            key: ValueKey('ov-${state.year}-${state.month}'),
            padding: EdgeInsets.fromLTRB(20, 8, 20, bottomInset),
            physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
            children: [
              if (state.data!.fromCache) StaggerIn(child: OfflineNote(text: s.offlineNote)),
              StaggerIn(index: 0, child: _LedgerCard(state: state)),
              const SizedBox(height: 14),
              StaggerIn(
                index: 1,
                child: Row(
                  children: [
                    for (final (i, status) in const ['accept', 'prossing', 'reject'].indexed) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: _StatusTile(
                          status: status,
                          count: switch (status) {
                            'accept' => e.acceptStatusNum ?? state.countOf(status),
                            'reject' => e.rejectStatusNum ?? state.countOf(status),
                            _ => e.processingStatusNum ?? state.countOf(status),
                          },
                          onTap: () => onOpenReceipts(status),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              StaggerIn(
                index: 2,
                child: _Section(
                  title: s.monthRhythm,
                  child: WeekBars(receipts: receipts, month: state.month, year: state.year),
                ),
              ),
              if (CategoryBreakdown.canShow(receipts)) ...[
                const SizedBox(height: 14),
                StaggerIn(index: 3, child: _Section(title: s.byCategory, child: CategoryBreakdown(receipts: receipts))),
              ],
              if (receipts.isNotEmpty) ...[
                const SizedBox(height: 22),
                StaggerIn(
                  index: 4,
                  child: Row(
                    children: [
                      Expanded(child: Text(s.latest, style: T.section(p))),
                      Pressable(
                        onTap: () => onOpenReceipts(null),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(s.seeAll, style: T.label(p).copyWith(color: p.plum, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                for (final (i, r) in receipts.take(3).indexed)
                  StaggerIn(
                    index: 5 + i,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ReceiptTile(receipt: r, heroPrefix: 'ov', onTap: () => onOpenReceipt(r, 'ov')),
                    ),
                  ),
              ],
            ],
          );
        }
        return RefreshIndicator(
          color: p.plum,
          backgroundColor: p.surface,
          onRefresh: () {
            final done = Completer<void>();
            context.read<MonthBloc>().add(MonthRefreshed(silent: true, done: done));
            return done.future;
          },
          child: AnimatedSwitcher(
            duration: Motion.page,
            switchInCurve: Motion.fluid,
            switchOutCurve: Motion.exit,
            transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
            child: body,
          ),
        );
      },
    );
  }
}

class _LedgerCard extends StatelessWidget {
  const _LedgerCard({required this.state});

  final MonthState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final e = state.data!.employee;
    final paid = e.totalAccepted ?? 0;
    final waiting = e.balance ?? 0;
    final total = e.total ?? paid + waiting;
    final share = paid + waiting == 0 ? 0 : (paid * 100 / (paid + waiting)).round();
    const onPlum = Colors.white;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: p.isDark ? const [Color(0xFF7A2160), Color(0xFF3B0F30)] : [p.plum, p.plumDeep],
        ),
        boxShadow: [
          BoxShadow(color: p.plum.withValues(alpha: p.isDark ? 0.18 : 0.35), blurRadius: 34, spreadRadius: -14, offset: const Offset(0, 18)),
        ],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -40,
            top: -50,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(shape: BoxShape.circle, color: p.saffron.withValues(alpha: 0.12)),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(s.totalClaims,
                        style: T.label(p).copyWith(color: onPlum.withValues(alpha: 0.78), fontSize: 14)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: onPlum.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text('${s.month(state.month)} ${state.year}',
                        style: T.small(p).copyWith(color: onPlum, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              CountUp(value: total, format: yen, style: T.hero(p).copyWith(color: onPlum)),
              const SizedBox(height: 18),
              Row(
                children: [
                  RingGauge(
                    paid: paid,
                    waiting: waiting,
                    size: 132,
                    stroke: 13,
                    paidColor: p.saffron,
                    waitingColor: onPlum.withValues(alpha: 0.6),
                    trackColor: onPlum.withValues(alpha: 0.12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CountUp(
                          value: share,
                          format: (v) => '$v%',
                          style: T.number(p, size: 26).copyWith(color: onPlum),
                        ),
                        Text(s.paidShare,
                            textAlign: TextAlign.center,
                            style: T.small(p).copyWith(color: onPlum.withValues(alpha: 0.75), fontSize: 11)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Legend(color: p.saffron, label: s.paid, value: paid),
                        const SizedBox(height: 14),
                        _Legend(color: onPlum.withValues(alpha: 0.6), label: s.balance, value: waiting),
                        const SizedBox(height: 14),
                        Row(children: [
                          Icon(Icons.history_rounded, size: 15, color: onPlum.withValues(alpha: 0.7)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${s.lastUpdate}: ${_lastDate(s, e.lastReceiptDate)}',
                              maxLines: 2,
                              style: T.small(p).copyWith(color: onPlum.withValues(alpha: 0.75)),
                            ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _lastDate(S s, String? raw) {
    if (raw == null || raw.isEmpty) return '–';
    final d = DateTime.tryParse(raw);
    if (d == null) return raw;
    return s.dayTitle(d, DateTime.now());
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, required this.value});

  final Color color;
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 10,
          height: 10,
          margin: const EdgeInsets.only(top: 5),
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: T.small(p).copyWith(color: Colors.white.withValues(alpha: 0.75))),
              CountUp(value: value, format: yen, style: T.number(p, size: 18).copyWith(color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({required this.status, required this.count, required this.onTap});

  final String status;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final look = statusLook(p, status);
    return Pressable(
      onTap: onTap,
      child: Surface(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        radius: 22,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: look.bg, shape: BoxShape.circle),
              child: Icon(look.icon, size: 19, color: look.fg),
            ),
            const SizedBox(height: 12),
            CountUp(value: count, format: (v) => '$v', style: T.number(p, size: 24)),
            const SizedBox(height: 2),
            Text(S.of(context).status(status),
                maxLines: 1, overflow: TextOverflow.ellipsis, style: T.small(p).copyWith(color: p.inkSoft)),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Surface(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: T.section(p)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _OverviewSkeleton extends StatelessWidget {
  const _OverviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        SkeletonBox(height: 250, radius: 30),
        SizedBox(height: 14),
        Row(children: [
          Expanded(child: SkeletonBox(height: 112, radius: 22)),
          SizedBox(width: 10),
          Expanded(child: SkeletonBox(height: 112, radius: 22)),
          SizedBox(width: 10),
          Expanded(child: SkeletonBox(height: 112, radius: 22)),
        ]),
        SizedBox(height: 14),
        SkeletonBox(height: 220, radius: 26),
      ],
    );
  }
}
