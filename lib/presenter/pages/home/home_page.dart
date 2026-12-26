import 'dart:ui';

import 'package:expenses_app/domain/entities/receipt/receipt_entity.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:expenses_app/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../blocs/month/month_bloc.dart';
import '../../l10n/strings.dart';
import '../../motion/motion.dart';
import '../../motion/routes.dart';
import '../../motion/widgets.dart';
import '../../theme/app_theme.dart';
import '../../theme/palette.dart';
import '../../widgets/avatar.dart';
import '../../widgets/segmented.dart';
import '../capture/capture_page.dart';
import '../profile/profile_sheet.dart';
import '../receipt/receipt_detail_page.dart';
import 'overview_tab.dart';
import 'receipts_tab.dart';
import 'widgets/month_strip.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.user});

  final UserEntity user;

  /// "Now" for the app; tests pin it.
  static DateTime Function() clock = DateTime.now;

  @override
  Widget build(BuildContext context) {
    final now = clock();
    return BlocProvider(
      create: (_) => sl<MonthBloc>()..add(MonthOpened(month: now.month, year: now.year)),
      child: _HomeView(user: user),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView({required this.user});

  final UserEntity user;

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  final _pages = PageController();
  int _tab = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTab(int i) {
    setState(() => _tab = i);
    _pages.animateToPage(i, duration: Motion.page, curve: Motion.fluid);
  }

  void _openReceipts(String? status) {
    context.read<MonthBloc>().add(ReceiptFilterChanged(status));
    _goTab(1);
  }

  void _openReceipt(ReceiptEntity r, String heroPrefix) {
    final bloc = context.read<MonthBloc>();
    Navigator.of(context).push(FluidRoute<void>(
      builder: (_) => BlocProvider.value(value: bloc, child: ReceiptDetailPage(receipt: r, heroPrefix: heroPrefix)),
    ));
  }

  Future<void> _newReceipt() async {
    final bloc = context.read<MonthBloc>();
    final sent = await Navigator.of(context).push<bool>(
      FluidRoute(fromBottom: true, builder: (_) => const CapturePage()),
    );
    if (sent == true) {
      final now = HomePage.clock();
      if (bloc.state.month == now.month && bloc.state.year == now.year) {
        bloc.add(MonthRefreshed(silent: true));
      } else {
        bloc.add(MonthOpened(month: now.month, year: now.year));
      }
      bloc.add(ReceiptFilterChanged(null));
      _goTab(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final now = HomePage.clock();
    final bottomInset = MediaQuery.paddingOf(context).bottom + 110;
    final name = widget.user.nameKanji.isNotEmpty ? widget.user.nameKanji : widget.user.email;
    return Scaffold(
      backgroundColor: p.paper,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            StaggerIn(child: Text(s.greeting(now.hour), style: T.label(p))),
                            const SizedBox(height: 2),
                            StaggerIn(
                              index: 1,
                              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: T.title(p)),
                            ),
                          ],
                        ),
                      ),
                      BlocBuilder<MonthBloc, MonthState>(
                        buildWhen: (a, b) => a.data?.employee.employeeImage != b.data?.employee.employeeImage,
                        builder: (context, state) => Pressable(
                          onTap: () => showProfileSheet(context, widget.user),
                          child: Hero(
                            tag: 'avatar',
                            child: Avatar(
                              name: '${widget.user.nameKanji} ${widget.user.familyNameKanji}',
                              url: state.data?.employee.employeeImage ?? '',
                              size: 48,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                BlocBuilder<MonthBloc, MonthState>(
                  buildWhen: (a, b) => a.month != b.month || a.year != b.year,
                  builder: (context, state) => MonthStrip(
                    month: state.month,
                    year: state.year,
                    now: now,
                    onPick: (m, y) => context.read<MonthBloc>().add(MonthOpened(month: m, year: y)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  child: AnimatedBuilder(
                    animation: _pages,
                    builder: (context, _) {
                      final pos = _pages.hasClients && _pages.position.haveDimensions ? _pages.page ?? 0 : _tab.toDouble();
                      return SegmentedPill(
                        labels: [s.thisMonth, s.receipts],
                        icons: const [Icons.donut_large_rounded, Icons.receipt_long_rounded],
                        selected: _tab,
                        position: pos,
                        onChanged: _goTab,
                      );
                    },
                  ),
                ),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: (i) => setState(() => _tab = i),
                    children: [
                      _KeepAlive(
                        child: OverviewTab(
                          bottomInset: bottomInset,
                          onOpenReceipts: _openReceipts,
                          onOpenReceipt: _openReceipt,
                        ),
                      ),
                      _KeepAlive(
                        child: ReceiptsTab(
                          now: now,
                          bottomInset: bottomInset,
                          onOpenReceipt: _openReceipt,
                          onNewReceipt: _newReceipt,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Soft fade so content slips under the capture button.
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                height: bottomInset,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [p.paper.withValues(alpha: 0), p.paper.withValues(alpha: 0.92), p.paper],
                    stops: const [0, 0.55, 1],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: MediaQuery.paddingOf(context).bottom + 22,
            child: Center(
              child: StaggerIn(index: 4, offset: 40, child: _CaptureButton(label: s.newReceipt, onTap: _newReceipt)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  const _CaptureButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 22, 8),
            decoration: BoxDecoration(
              color: p.isDark ? p.surfaceHigh.withValues(alpha: 0.94) : p.ink.withValues(alpha: 0.92),
              border: p.isDark ? Border.all(color: p.line) : null,
              borderRadius: BorderRadius.circular(99),
              boxShadow: [BoxShadow(color: p.shadow, blurRadius: 30, offset: const Offset(0, 14))],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [p.saffron, const Color(0xFFF7C56F)]),
                  ),
                  child: const Icon(Icons.photo_camera_rounded, color: Color(0xFF3B2410), size: 22),
                ),
                const SizedBox(width: 12),
                Text(label,
                    style: const TextStyle(
                        fontFamily: Fonts.display, fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
