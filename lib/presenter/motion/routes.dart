import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Page push: the new page slides in a short way while it fades up, and the
/// page below drifts back a little, like iOS but calmer.
class FluidRoute<T> extends PageRouteBuilder<T> {
  FluidRoute({required WidgetBuilder builder, super.settings, this.fromBottom = false})
      : super(
          transitionDuration: Motion.page,
          reverseTransitionDuration: Motion.pageBack,
          pageBuilder: (context, _, _) => builder(context),
        );

  final bool fromBottom;

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final enter = CurvedAnimation(parent: animation, curve: Motion.fluid, reverseCurve: Motion.fluid.flipped);
    final back = CurvedAnimation(parent: secondaryAnimation, curve: Motion.fluid, reverseCurve: Motion.fluid.flipped);
    final start = fromBottom ? const Offset(0, 0.12) : Offset(rtl ? -0.18 : 0.18, 0);
    return SlideTransition(
      position: Tween(begin: Offset.zero, end: Offset(rtl ? 0.06 : -0.06, 0)).animate(back),
      child: FadeTransition(
        opacity: Tween(begin: 1.0, end: 0.6).animate(back),
        child: SlideTransition(
          position: Tween(begin: start, end: Offset.zero).animate(enter),
          child: FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: const Interval(0, 0.6, curve: Curves.easeOut)),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Page transitions for the whole theme.
class FluidPageTransitionsBuilder extends PageTransitionsBuilder {
  const FluidPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final enter = CurvedAnimation(parent: animation, curve: Motion.fluid);
    return FadeTransition(
      opacity: enter,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(enter),
        child: child,
      ),
    );
  }
}

/// A bottom sheet that rises on the fluid curve over a soft dim, with a
/// grabber, rounded top and room for the home indicator.
Future<T?> showFluidSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool scrollable = false,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.32),
    sheetAnimationStyle: const AnimationStyle(
      duration: Motion.page,
      reverseDuration: Motion.pageBack,
      curve: Motion.fluid,
      reverseCurve: Motion.exit,
    ),
    builder: builder,
  );
}
