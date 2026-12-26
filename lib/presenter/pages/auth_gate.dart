import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../blocs/auth/authentication_bloc.dart';
import '../l10n/strings.dart';
import '../motion/motion.dart';
import '../theme/app_theme.dart';
import '../theme/palette.dart';
import '../widgets/brand_mark.dart';
import 'home/home_page.dart';
import 'login/login_page.dart';

/// Chooses between the splash, sign-in and home, and moves between them with
/// one slow cross-fade and a small lift.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  /// How long the splash stays at least, so the mark can finish its stroke.
  static Duration splashTime = const Duration(milliseconds: 1250);

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _splashDone = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(AuthGate.splashTime, () {
      if (mounted) setState(() => _splashDone = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthenticationBloc, AuthenticationState>(
      buildWhen: (a, b) => a.runtimeType != b.runtimeType,
      builder: (context, state) {
        final Widget child;
        if (!_splashDone || state is AuthenticationInitial || state is AuthenticationLoading) {
          child = const _Splash(key: ValueKey('splash'));
        } else if (state is AuthenticationAuthenticated) {
          child = HomePage(key: const ValueKey('home'), user: state.user);
        } else {
          child = const LoginPage(key: ValueKey('login'));
        }
        return AnimatedSwitcher(
          duration: Motion.page,
          reverseDuration: Motion.medium,
          switchInCurve: Motion.fluid,
          switchOutCurve: Motion.exit,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: ScaleTransition(scale: Tween(begin: 0.97, end: 1.0).animate(anim), child: child),
          ),
          child: child,
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.paper,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandMark(size: 84),
            const SizedBox(height: 22),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: const Interval(0.45, 1, curve: Motion.enter),
              builder: (context, t, child) =>
                  Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 10 * (1 - t)), child: child)),
              child: Text(S.of(context).appName, style: T.title(p).copyWith(color: p.plum, letterSpacing: 1)),
            ),
          ],
        ),
      ),
    );
  }
}
