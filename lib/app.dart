import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/app_settings.dart';
import 'injection_container.dart';
import 'presenter/blocs/auth/authentication_bloc.dart';
import 'presenter/pages/auth_gate.dart';
import 'presenter/theme/app_theme.dart';
import 'presenter/theme/palette.dart';

class ExpensesApp extends StatelessWidget {
  const ExpensesApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = sl<AppSettings>();
    return BlocProvider(
      create: (_) => sl<AuthenticationBloc>()..add(AppStarted()),
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => MaterialApp(
          title: 'Baitoko',
          debugShowCheckedModeBanner: false,
          locale: settings.locale,
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: AppTheme.of(Palette.light),
          darkTheme: AppTheme.of(Palette.dark),
          themeMode: settings.themeMode,
          themeAnimationDuration: const Duration(milliseconds: 520),
          themeAnimationCurve: Curves.easeInOutCubic,
          home: const AuthGate(),
        ),
      ),
    );
  }
}
