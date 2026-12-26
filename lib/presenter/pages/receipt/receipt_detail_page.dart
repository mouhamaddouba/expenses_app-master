import 'dart:async';

import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../blocs/month/month_bloc.dart';
import '../../l10n/strings.dart';
import '../../motion/motion.dart';
import '../../motion/routes.dart';
import '../../motion/widgets.dart';
import '../../theme/app_theme.dart';
import '../../theme/palette.dart';
import '../../widgets/buttons.dart';
import '../../widgets/receipt_image.dart';
import '../../widgets/sheet.dart';
import '../../widgets/status_stamp.dart';
import '../../widgets/surface.dart';
import '../../widgets/toast.dart';
import '../home/home_page.dart';
import '../home/widgets/category.dart';

class ReceiptDetailPage extends StatelessWidget {
  const ReceiptDetailPage({super.key, required this.receipt, this.heroPrefix = 'r'});

  final ReceiptEntity receipt;
  final String heroPrefix;

  Future<void> _delete(BuildContext context) async {
    final s = S.of(context);
    final ok = await confirmSheet(
      context,
      title: s.deleteQuestion,
      message: s.deleteHint,
      confirm: s.delete,
      icon: Icons.delete_outline_rounded,
    );
    if (!ok || !context.mounted) return;
    final done = Completer<bool>();
    context.read<MonthBloc>().add(ReceiptRemoved(receipt.sId, done: done));
    final deleted = await done.future;
    if (!context.mounted) return;
    showToast(context, deleted ? s.deleted : s.deleteFailed, tone: deleted ? ToastTone.good : ToastTone.bad);
    if (deleted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final when = receipt.dateTime;
    final title = receipt.shopName.isNotEmpty ? receipt.shopName : '${s.receipt} ${s.category(receipt.type)}';
    final busy = context.select<MonthBloc, bool>((b) => b.state.removing.contains(receipt.sId));
    return Scaffold(
      backgroundColor: p.paper,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Directionality.of(context) == TextDirection.rtl
                        ? Icons.arrow_forward_rounded
                        : Icons.arrow_back_rounded,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(s.details, style: T.section(p))),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                physics: const BouncingScrollPhysics(),
                children: [
                  Pressable(
                    scale: 0.98,
                    onTap: () => Navigator.of(context).push(FluidRoute<void>(
                      fromBottom: true,
                      builder: (_) => _FullImage(url: receipt.img, tag: '$heroPrefix-${receipt.sId}'),
                    )),
                    child: Stack(
                      children: [
                        Hero(
                          tag: '$heroPrefix-${receipt.sId}',
                          child: Container(
                            height: 360,
                            decoration: BoxDecoration(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(color: p.line),
                              boxShadow: [BoxShadow(color: p.shadow, blurRadius: 30, offset: const Offset(0, 16))],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ReceiptImage(receipt.img, fit: BoxFit.contain, alignment: Alignment.center),
                          ),
                        ),
                        PositionedDirectional(
                          bottom: 14,
                          start: 14,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: p.ink.withValues(alpha: 0.72),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.zoom_out_map_rounded, size: 14, color: Colors.white),
                              const SizedBox(width: 6),
                              Text(s.pinchHint, style: T.small(p).copyWith(color: Colors.white)),
                            ]),
                          ),
                        ),
                        PositionedDirectional(
                          bottom: 46,
                          end: 10,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 900),
                            curve: const Interval(0.35, 1, curve: Motion.pop),
                            builder: (context, t, child) => Opacity(
                              opacity: t.clamp(0, 1),
                              child: Transform.scale(scale: 1.6 - 0.6 * t, child: child),
                            ),
                            child: InkStamp(status: receipt.status, size: 96),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  StaggerIn(
                    index: 2,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: T.title(p)),
                              const SizedBox(height: 4),
                              CountUp(value: receipt.amount, format: yen, style: T.hero(p).copyWith(fontSize: 34)),
                            ],
                          ),
                        ),
                        StatusPill(receipt.status),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  StaggerIn(
                    index: 3,
                    child: Surface(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      child: Column(
                        children: [
                          _InfoRow(
                            icon: Icons.event_rounded,
                            label: s.sentOn,
                            value: when == null
                                ? receipt.date
                                : '${s.dayTitle(when, HomePage.clock())}${receipt.time.isNotEmpty ? '  ·  ${receipt.time}' : ''}',
                          ),
                          if (receipt.type.isNotEmpty)
                            _InfoRow(
                              icon: categoryIcon(receipt.type),
                              iconColor: categoryColor(p, receipt.type),
                              label: s.categoryLabel,
                              value: s.category(receipt.type),
                            ),
                          if (receipt.shopName.isNotEmpty)
                            _InfoRow(icon: Icons.storefront_rounded, label: s.shop, value: receipt.shopName),
                          _InfoRow(icon: Icons.tag_rounded, label: s.reference, value: receipt.sId.toUpperCase(), last: true),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  StaggerIn(index: 4, child: _Journey(status: receipt.status)),
                  const SizedBox(height: 22),
                  StaggerIn(
                    index: 5,
                    child: busy
                        ? const Center(child: SizedBox(width: 26, height: 26, child: CircularProgressIndicator(strokeWidth: 2.4)))
                        : SoftButton(
                            label: s.deleteReceipt,
                            icon: Icons.delete_outline_rounded,
                            fg: p.reject,
                            bg: p.rejectTint,
                            onTap: () => _delete(context),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.label, required this.value, this.iconColor, this.last = false});

  final IconData icon;
  final String label;
  final String value;
  final Color? iconColor;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13),
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: p.line))),
      child: Row(
        children: [
          Icon(icon, size: 19, color: iconColor ?? p.inkFaint),
          const SizedBox(width: 12),
          Text(label, style: T.label(p)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: T.body(p).copyWith(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}

/// Sent → with accounting → accepted or rejected, with the line filling in.
class _Journey extends StatelessWidget {
  const _Journey({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final done = status == 'accept' || status == 'reject';
    final last = status == 'reject' ? s.stepRejected : s.stepAccepted;
    final lastLook = statusLook(p, status == 'reject' ? 'reject' : 'accept');
    final reached = done ? 3 : 2;
    final steps = [
      (s.stepSent, Icons.upload_rounded, p.plum),
      (s.stepReview, Icons.schedule_rounded, p.waiting),
      (last, lastLook.icon, lastLook.fg),
    ];
    return Surface(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(s.journey, style: T.section(p)),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: (reached - 1) / 2),
            duration: const Duration(milliseconds: 1200),
            curve: Motion.fluid,
            builder: (context, fill, _) => Column(
              children: [
                SizedBox(
                  height: 40,
                  child: LayoutBuilder(builder: (context, box) {
                    final w = box.maxWidth;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        PositionedDirectional(
                          start: w / 6,
                          end: w / 6,
                          child: Container(height: 4, decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(9))),
                        ),
                        PositionedDirectional(
                          start: w / 6,
                          child: Container(
                            height: 4,
                            width: (w * 2 / 3) * fill,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(colors: [p.plum, done ? lastLook.fg : p.waiting]),
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            for (var i = 0; i < 3; i++)
                              Expanded(
                                child: Center(
                                  child: AnimatedContainer(
                                    duration: Motion.medium,
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: fill * 2 >= i - 0.05 ? steps[i].$3 : p.surfaceHigh,
                                      border: Border.all(color: fill * 2 >= i - 0.05 ? steps[i].$3 : p.line, width: 2),
                                    ),
                                    child: Icon(steps[i].$2,
                                        size: 18, color: fill * 2 >= i - 0.05 ? Colors.white : p.inkFaint),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    );
                  }),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (var i = 0; i < 3; i++)
                      Expanded(
                        child: Text(steps[i].$1,
                            textAlign: TextAlign.center,
                            style: T.small(p).copyWith(
                              color: i < reached ? p.ink : p.inkFaint,
                              fontWeight: i < reached ? FontWeight.w600 : FontWeight.w400,
                            )),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FullImage extends StatelessWidget {
  const _FullImage({required this.url, required this.tag});

  final String url;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E0B10),
      body: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              maxScale: 5,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Hero(tag: tag, child: ReceiptImage(url, fit: BoxFit.contain, alignment: Alignment.center)),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: RoundIconButton(
                icon: Icons.close_rounded,
                bg: Colors.white.withValues(alpha: 0.12),
                fg: Colors.white,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
