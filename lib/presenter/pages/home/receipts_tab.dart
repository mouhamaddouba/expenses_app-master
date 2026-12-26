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
import '../../widgets/buttons.dart';
import '../../widgets/sheet.dart';
import '../../widgets/skeleton.dart';
import '../../widgets/status_stamp.dart';
import '../../widgets/toast.dart';
import '../login/login_page.dart' show failureText;
import 'widgets/receipt_tile.dart';

/// All receipts of the month, by day, with a status filter. Swipe one away
/// to delete it; the rest glide up to close the gap.
class ReceiptsTab extends StatelessWidget {
  const ReceiptsTab({
    super.key,
    required this.onOpenReceipt,
    required this.onNewReceipt,
    required this.bottomInset,
    required this.now,
  });

  final void Function(ReceiptEntity receipt, String heroPrefix) onOpenReceipt;
  final VoidCallback onNewReceipt;
  final double bottomInset;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonthBloc, MonthState>(
      builder: (context, state) {
        final p = context.palette;
        final s = S.of(context);
        final bloc = context.read<MonthBloc>();
        Widget body;
        if (state.data == null && state.status == MonthStatus.failure) {
          body = LoadError(key: const ValueKey('err'), state: state);
        } else if (state.data == null) {
          body = ListView(
            key: const ValueKey('sk'),
            padding: const EdgeInsets.fromLTRB(20, 60, 20, 40),
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < 6; i++)
                const Padding(padding: EdgeInsets.only(bottom: 10), child: SkeletonBox(height: 88, radius: 22)),
            ],
          );
        } else if (state.receipts.isEmpty) {
          body = _Empty(
            key: const ValueKey('empty'),
            title: s.emptyMonth,
            hint: s.emptyMonthHint,
            action: state.month == now.month && state.year == now.year ? onNewReceipt : null,
          );
        } else {
          body = _ReceiptList(
            key: ValueKey('list-${state.year}-${state.month}'),
            state: state,
            now: now,
            bottomInset: bottomInset,
            onOpen: (r) => onOpenReceipt(r, 'r'),
            onDelete: (r) async {
              final ok = await confirmSheet(
                context,
                title: s.deleteQuestion,
                message: s.deleteHint,
                confirm: s.delete,
                icon: Icons.delete_outline_rounded,
              );
              if (!ok || !context.mounted) return;
              final done = Completer<bool>();
              bloc.add(ReceiptRemoved(r.sId, done: done));
              final deleted = await done.future;
              if (context.mounted) {
                showToast(context, deleted ? s.deleted : s.deleteFailed, tone: deleted ? ToastTone.good : ToastTone.bad);
              }
            },
          );
        }
        return Column(
          children: [
            AnimatedOpacity(
              duration: Motion.medium,
              opacity: state.data == null ? 0 : 1,
              child: _Filters(state: state),
            ),
            Expanded(
              child: RefreshIndicator(
                color: p.plum,
                backgroundColor: p.surface,
                onRefresh: () {
                  final done = Completer<void>();
                  bloc.add(MonthRefreshed(silent: true, done: done));
                  return done.future;
                },
                child: AnimatedSwitcher(
                  duration: Motion.page,
                  switchInCurve: Motion.fluid,
                  switchOutCurve: Motion.exit,
                  transitionBuilder: (child, a) => FadeTransition(opacity: a, child: child),
                  child: body,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters({required this.state});

  final MonthState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final items = <(String?, String, int)>[
      (null, s.all, state.receipts.length),
      ('accept', s.status('accept'), state.countOf('accept')),
      ('prossing', s.status('prossing'), state.countOf('prossing')),
      ('reject', s.status('reject'), state.countOf('reject')),
    ];
    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
        children: [
          for (final (key, label, count) in items)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Builder(builder: (context) {
                final selected = state.filter == key;
                final look = key == null ? (fg: p.ink, bg: p.surfaceHigh, icon: Icons.all_inbox_rounded) : statusLook(p, key);
                return Pressable(
                  key: ValueKey('filter-${key ?? 'all'}'),
                  scale: 0.94,
                  onTap: () => context.read<MonthBloc>().add(ReceiptFilterChanged(key)),
                  child: AnimatedContainer(
                    duration: Motion.medium,
                    curve: Motion.fluid,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: selected ? (key == null ? p.ink : look.bg) : p.surface,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: selected ? (key == null ? p.ink : look.fg.withValues(alpha: 0.5)) : p.line),
                    ),
                    child: Row(
                      children: [
                        if (key != null) ...[
                          Icon(look.icon, size: 15, color: look.fg),
                          const SizedBox(width: 5),
                        ],
                        Text(label,
                            style: TextStyle(
                              fontFamily: Fonts.display,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected ? (key == null ? p.paper : look.fg) : p.inkSoft,
                            )),
                        const SizedBox(width: 6),
                        AnimatedContainer(
                          duration: Motion.medium,
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                          decoration: BoxDecoration(
                            color: selected
                                ? (key == null ? p.paper.withValues(alpha: 0.2) : look.fg.withValues(alpha: 0.15))
                                : p.line.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text('$count',
                              style: TextStyle(
                                fontFamily: Fonts.display,
                                fontSize: 11.5,
                                color: selected ? (key == null ? p.paper : look.fg) : p.inkSoft,
                              )),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
        ],
      ),
    );
  }
}

/// A flat list of day headers and tiles that animates rows in and out.
class _ReceiptList extends StatefulWidget {
  const _ReceiptList({
    super.key,
    required this.state,
    required this.now,
    required this.bottomInset,
    required this.onOpen,
    required this.onDelete,
  });

  final MonthState state;
  final DateTime now;
  final double bottomInset;
  final ValueChanged<ReceiptEntity> onOpen;
  final ValueChanged<ReceiptEntity> onDelete;

  @override
  State<_ReceiptList> createState() => _ReceiptListState();
}

class _Row {
  _Row(this.key, {this.receipt, this.day});
  final String key;
  final ReceiptEntity? receipt;
  final DateTime? day;
  bool leaving = false;
  bool entering = false;
}

class _ReceiptListState extends State<_ReceiptList> {
  List<_Row> _rows = [];

  @override
  void initState() {
    super.initState();
    _rows = _build(widget.state.visible);
  }

  List<_Row> _build(List<ReceiptEntity> receipts) {
    final rows = <_Row>[];
    String? lastDay;
    for (final r in receipts) {
      final d = r.dateTime;
      final dayKey = d == null ? r.date : '${d.year}-${d.month}-${d.day}';
      if (dayKey != lastDay) {
        rows.add(_Row('h-$dayKey', day: d));
        lastDay = dayKey;
      }
      rows.add(_Row('r-${r.sId}', receipt: r));
    }
    return rows;
  }

  @override
  void didUpdateWidget(_ReceiptList old) {
    super.didUpdateWidget(old);
    if (identical(old.state.visible, widget.state.visible) && old.state.filter == widget.state.filter) return;
    final next = _build(widget.state.visible);
    final nextKeys = next.map((r) => r.key).toSet();
    final oldKeys = _rows.where((r) => !r.leaving).map((r) => r.key).toSet();
    // Keep leaving rows in place so they can fold away.
    final merged = <_Row>[];
    var j = 0;
    for (final row in _rows) {
      if (!nextKeys.contains(row.key)) {
        merged.add(row..leaving = true);
        continue;
      }
      while (j < next.length && next[j].key != row.key) {
        if (!oldKeys.contains(next[j].key)) merged.add(next[j]..entering = true);
        j++;
      }
      if (j < next.length) {
        merged.add(next[j]);
        j++;
      }
    }
    for (; j < next.length; j++) {
      if (!merged.any((m) => m.key == next[j].key)) merged.add(next[j]..entering = true);
    }
    setState(() => _rows = merged);
  }

  void _gone(String key) {
    if (!mounted) return;
    setState(() => _rows.removeWhere((r) => r.key == key && r.leaving));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    if (_rows.every((r) => r.leaving) && widget.state.visible.isEmpty) {
      return _Empty(title: s.emptyFilter, hint: '', action: null);
    }
    return ListView.builder(
      padding: EdgeInsets.fromLTRB(20, 0, 20, widget.bottomInset),
      physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
      itemCount: _rows.length,
      itemBuilder: (context, i) {
        final row = _rows[i];
        final Widget child;
        if (row.receipt == null) {
          child = Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 8),
            child: Text(row.day == null ? '' : s.dayTitle(row.day!, widget.now),
                style: T.label(p).copyWith(color: p.inkSoft, fontWeight: FontWeight.w600)),
          );
        } else {
          final r = row.receipt!;
          child = Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Dismissible(
              key: ValueKey('d-${r.sId}'),
              direction: DismissDirection.endToStart,
              confirmDismiss: (_) async {
                widget.onDelete(r);
                return false;
              },
              background: Container(
                alignment: AlignmentDirectional.centerEnd,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                decoration: BoxDecoration(color: p.rejectTint, borderRadius: BorderRadius.circular(22)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(s.swipeDelete, style: T.label(p).copyWith(color: p.reject, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 8),
                  Icon(Icons.delete_outline_rounded, color: p.reject),
                ]),
              ),
              child: ReceiptTile(
                receipt: r,
                busy: widget.state.removing.contains(r.sId),
                onTap: () => widget.onOpen(r),
              ),
            ),
          );
        }
        return _AnimatedRow(
          key: ValueKey(row.key),
          leaving: row.leaving,
          entering: row.entering,
          onGone: () => _gone(row.key),
          child: StaggerIn(index: i, child: child),
        );
      },
    );
  }
}

class _AnimatedRow extends StatefulWidget {
  const _AnimatedRow({super.key, required this.child, required this.leaving, required this.entering, required this.onGone});

  final Widget child;
  final bool leaving;
  final bool entering;
  final VoidCallback onGone;

  @override
  State<_AnimatedRow> createState() => _AnimatedRowState();
}

class _AnimatedRowState extends State<_AnimatedRow> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: Motion.medium, value: widget.entering ? 0 : 1);

  @override
  void initState() {
    super.initState();
    if (widget.entering) _c.forward();
    if (widget.leaving) _leave();
  }

  @override
  void didUpdateWidget(_AnimatedRow old) {
    super.didUpdateWidget(old);
    if (widget.leaving && !old.leaving) _leave();
  }

  Future<void> _leave() async {
    await _c.animateBack(0, curve: Motion.fluid);
    widget.onGone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Motion.fluid);
    return SizeTransition(
      sizeFactor: a,
      alignment: AlignmentDirectional.topCenter,
      child: FadeTransition(
        opacity: a,
        child: ScaleTransition(scale: Tween(begin: 0.94, end: 1.0).animate(a), child: widget.child),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({super.key, required this.title, required this.hint, this.action});

  final String title;
  final String hint;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(36, 50, 36, 120),
      children: [
        Center(
          child: Breathing(
            period: const Duration(milliseconds: 3200),
            builder: (context, t) => Transform.translate(
              offset: Offset(0, -6 * t),
              child: Transform.rotate(angle: -0.06 + 0.04 * t, child: _PaperSlip(p: p)),
            ),
          ),
        ),
        const SizedBox(height: 26),
        StaggerIn(index: 1, child: Text(title, textAlign: TextAlign.center, style: T.title(p))),
        if (hint.isNotEmpty) ...[
          const SizedBox(height: 6),
          StaggerIn(index: 2, child: Text(hint, textAlign: TextAlign.center, style: T.label(p))),
        ],
        if (action != null) ...[
          const SizedBox(height: 24),
          StaggerIn(
            index: 3,
            child: PrimaryButton(label: s.newReceipt, icon: Icons.photo_camera_rounded, onTap: action),
          ),
        ],
      ],
    );
  }
}

class _PaperSlip extends StatelessWidget {
  const _PaperSlip({required this.p});

  final Palette p;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 150,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.line, width: 1.4),
        boxShadow: [BoxShadow(color: p.shadow, blurRadius: 30, offset: const Offset(0, 16))],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 56, height: 10, decoration: BoxDecoration(color: p.plumTint, borderRadius: BorderRadius.circular(9))),
          const SizedBox(height: 14),
          for (final w in [70.0, 52.0, 78.0, 40.0])
            Container(
              width: w,
              height: 6,
              margin: const EdgeInsets.only(bottom: 9),
              decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(9)),
            ),
          const Spacer(),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: p.saffron, width: 2),
              ),
              child: Icon(Icons.add_rounded, color: p.saffron, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when a month could not be loaded and nothing is cached.
class LoadError extends StatelessWidget {
  const LoadError({super.key, required this.state});

  final MonthState state;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(36, 70, 36, 120),
      children: [
        Center(
          child: Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(color: p.rejectTint, shape: BoxShape.circle),
            child: Icon(Icons.cloud_off_rounded, color: p.reject, size: 34),
          ),
        ),
        const SizedBox(height: 18),
        Text(s.loadFailed, textAlign: TextAlign.center, style: T.title(p)),
        const SizedBox(height: 6),
        Text(failureText(s, state.failure), textAlign: TextAlign.center, style: T.label(p)),
        const SizedBox(height: 22),
        SoftButton(
          label: s.retry,
          icon: Icons.refresh_rounded,
          onTap: () => context.read<MonthBloc>().add(MonthRefreshed()),
        ),
      ],
    );
  }
}

/// A quiet line on top of the content when it came from the phone's copy.
class OfflineNote extends StatelessWidget {
  const OfflineNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(color: p.waitingTint, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Icon(Icons.wifi_off_rounded, size: 18, color: p.waiting),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: T.label(p).copyWith(color: p.ink))),
      ]),
    );
  }
}
