import 'dart:async';

import 'package:email_validator/email_validator.dart';
import 'package:expenses_app/core/app_settings.dart';
import 'package:expenses_app/core/config/app_config.dart';
import 'package:expenses_app/core/failure/failures.dart';
import 'package:expenses_app/data/mock/mock_engine.dart';
import 'package:expenses_app/domain/usecases/authentication/login_by_email.dart';
import 'package:expenses_app/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../blocs/auth/authentication_bloc.dart';
import '../../blocs/login/login_bloc.dart';
import '../../l10n/strings.dart';
import '../../motion/motion.dart';
import '../../motion/widgets.dart';
import '../../theme/app_theme.dart';
import '../../theme/palette.dart';
import '../../widgets/brand_mark.dart';
import '../../widgets/buttons.dart';
import '../../widgets/input_field.dart';
import '../../widgets/surface.dart';
import '../../widgets/washi_backdrop.dart';

String failureText(S s, AppFailure? f) => switch (f) {
      EmailPasswordFailure() => s.wrongLogin,
      NoInternetFailure() => s.noInternet,
      ServerFailure() => s.serverDown,
      _ => s.unexpected,
    };

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(sl<LoginByEmail>(), context.read<AuthenticationBloc>()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  Timer? _typing;

  @override
  void dispose() {
    _typing?.cancel();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_form.currentState?.validate() ?? false) {
      context.read<LoginBloc>().add(LoginButtonPressed(email: _email.text, password: _password.text));
    }
  }

  /// Types the demo account in, one letter at a time.
  void _fillDemo() {
    _typing?.cancel();
    const email = MockEngine.demoEmail;
    const pass = MockEngine.demoPassword;
    var i = 0;
    _email.clear();
    _password.clear();
    _typing = Timer.periodic(const Duration(milliseconds: 28), (t) {
      if (i < email.length) {
        _email.text = email.substring(0, i + 1);
      } else if (i < email.length + pass.length) {
        _password.text = pass.substring(0, i - email.length + 1);
      } else {
        t.cancel();
      }
      i++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = S.of(context);
    final settings = sl<AppSettings>();
    return Scaffold(
      backgroundColor: p.paper,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, child: WashiBackdrop(height: 420)),
          SafeArea(
            child: BlocBuilder<LoginBloc, LoginState>(
              builder: (context, state) {
                final loading = state is LoginLoading || state is LoginSucceeded;
                final failure = state is LoginFailure ? state : null;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(22, 8, 22, 28),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Pressable(
                        onTap: () => settings.setLocale(Locale(s.ar ? 'en' : 'ar')),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: p.surface.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(color: p.line),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.translate_rounded, size: 16, color: p.inkSoft),
                            const SizedBox(width: 6),
                            Text(s.ar ? 'English' : 'العربية', style: T.label(p).copyWith(color: p.ink)),
                          ]),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    const Center(child: BrandMark(size: 72)),
                    const SizedBox(height: 18),
                    StaggerIn(
                      index: 2,
                      child: Text(s.appName, textAlign: TextAlign.center, style: T.hero(p).copyWith(color: p.plumDeep)),
                    ),
                    const SizedBox(height: 6),
                    StaggerIn(
                      index: 3,
                      child: Text(s.appTagline, textAlign: TextAlign.center, style: T.label(p).copyWith(fontSize: 15)),
                    ),
                    const SizedBox(height: 30),
                    StaggerIn(
                      index: 5,
                      offset: 40,
                      child: Shake(
                        trigger: failure?.attempt ?? 0,
                        child: Surface(
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                          child: Form(
                            key: _form,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(s.welcomeBack, style: T.title(p)),
                                const SizedBox(height: 4),
                                Text(s.signInHint, style: T.label(p)),
                                const SizedBox(height: 20),
                                InputField(
                                  controller: _email,
                                  label: s.email,
                                  icon: Icons.alternate_email_rounded,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  textDirection: TextDirection.ltr,
                                  validator: (v) {
                                    final value = (v ?? '').trim();
                                    if (value.isEmpty) return s.emailRequired;
                                    if (!EmailValidator.validate(value)) return s.emailInvalid;
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                InputField(
                                  controller: _password,
                                  label: s.password,
                                  icon: Icons.lock_outline_rounded,
                                  obscure: true,
                                  textInputAction: TextInputAction.done,
                                  textDirection: TextDirection.ltr,
                                  onSubmitted: (_) => _submit(),
                                  validator: (v) => (v ?? '').length < 6 ? s.passwordShort : null,
                                ),
                                AnimatedSize(
                                  duration: Motion.medium,
                                  curve: Motion.fluid,
                                  child: failure == null
                                      ? const SizedBox(height: 20)
                                      : Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          child: Row(children: [
                                            Icon(Icons.error_outline_rounded, color: p.reject, size: 18),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(failureText(s, failure.failure),
                                                  style: T.label(p).copyWith(color: p.reject)),
                                            ),
                                          ]),
                                        ),
                                ),
                                PrimaryButton(label: s.signIn, loading: loading, onTap: _submit),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (AppConfig.useMockApi) ...[
                      const SizedBox(height: 18),
                      StaggerIn(
                        index: 7,
                        child: Center(
                          child: Pressable(
                            onTap: _fillDemo,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: p.saffronTint,
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: p.saffron.withValues(alpha: 0.4)),
                              ),
                              child: Row(mainAxisSize: MainAxisSize.min, children: [
                                Icon(Icons.auto_awesome_rounded, size: 17, color: p.saffron),
                                const SizedBox(width: 8),
                                Text(s.tryDemo, style: T.label(p).copyWith(color: p.ink, fontWeight: FontWeight.w600)),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    ],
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
