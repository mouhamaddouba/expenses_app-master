import 'package:expenses_app/core/app_settings.dart';
import 'package:expenses_app/core/config/app_config.dart';
import 'package:expenses_app/domain/entities/user/user_entity.dart';
import 'package:expenses_app/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../blocs/auth/authentication_bloc.dart';
import '../../blocs/month/month_bloc.dart';
import '../../l10n/strings.dart';
import '../../motion/routes.dart';
import '../../motion/widgets.dart';
import '../../theme/app_theme.dart';
import '../../theme/palette.dart';
import '../../widgets/avatar.dart';
import '../../widgets/buttons.dart';
import '../../widgets/segmented.dart';
import '../../widgets/sheet.dart';

Future<void> showProfileSheet(BuildContext context, UserEntity user) {
  final auth = context.read<AuthenticationBloc>();
  final month = context.read<MonthBloc>();
  return showFluidSheet<void>(
    context,
    builder: (_) => MultiBlocProvider(
      providers: [BlocProvider.value(value: auth), BlocProvider.value(value: month)],
      child: ProfileSheet(user: user),
    ),
  );
}

class ProfileSheet extends StatelessWidget {
  const ProfileSheet({super.key, required this.user});

  final UserEntity user;

  @override
  Widget build(BuildContext context) {
    final settings = sl<AppSettings>();
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final p = context.palette;
        final s = S.of(context);
        final state = context.watch<MonthBloc>().state;
        final name = '${user.nameKanji} ${user.familyNameKanji}'.trim();
        final themeIndex = switch (settings.themeMode) {
          ThemeMode.light => 0,
          ThemeMode.dark => 1,
          ThemeMode.system => 2,
        };
        return SheetFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Hero(
                  tag: 'avatar',
                  child: Avatar(name: name, url: state.data?.employee.employeeImage ?? '', size: 84),
                ),
              ),
              const SizedBox(height: 12),
              StaggerIn(child: Text(name.isEmpty ? user.email : name, textAlign: TextAlign.center, style: T.title(p))),
              StaggerIn(
                index: 1,
                child: Text(user.email, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: T.label(p)),
              ),
              const SizedBox(height: 10),
              StaggerIn(
                index: 2,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(color: p.plumTint, borderRadius: BorderRadius.circular(99)),
                    child: Text('${state.receipts.length} ${s.receiptsThisMonth}',
                        style: T.label(p).copyWith(color: p.plum, fontWeight: FontWeight.w600)),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              StaggerIn(index: 3, child: _Label(text: s.language, icon: Icons.translate_rounded)),
              const SizedBox(height: 8),
              StaggerIn(
                index: 3,
                child: SegmentedPill(
                  labels: const ['العربية', 'English'],
                  selected: s.ar ? 0 : 1,
                  onChanged: (i) => settings.setLocale(Locale(i == 0 ? 'ar' : 'en')),
                ),
              ),
              const SizedBox(height: 16),
              StaggerIn(index: 4, child: _Label(text: s.appearance, icon: Icons.contrast_rounded)),
              const SizedBox(height: 8),
              StaggerIn(
                index: 4,
                child: SegmentedPill(
                  labels: [s.light, s.dark, s.auto],
                  icons: const [Icons.light_mode_rounded, Icons.dark_mode_rounded, Icons.brightness_auto_rounded],
                  selected: themeIndex,
                  onChanged: (i) => settings.setThemeMode([ThemeMode.light, ThemeMode.dark, ThemeMode.system][i]),
                ),
              ),
              const SizedBox(height: 16),
              StaggerIn(
                index: 5,
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: p.paper, borderRadius: BorderRadius.circular(18)),
                  child: Row(children: [
                    Icon(Icons.dns_rounded, size: 20, color: p.inkFaint),
                    const SizedBox(width: 10),
                    Text(s.server, style: T.label(p)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppConfig.useMockApi ? s.demoServer : Uri.parse(AppConfig.apiBaseUrl).host,
                        textAlign: TextAlign.end,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: T.label(p).copyWith(color: p.ink, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 18),
              StaggerIn(
                index: 6,
                child: SoftButton(
                  label: s.signOut,
                  icon: Icons.logout_rounded,
                  fg: p.reject,
                  bg: p.rejectTint,
                  onTap: () async {
                    final auth = context.read<AuthenticationBloc>();
                    final ok = await confirmSheet(
                      context,
                      title: s.signOutQuestion,
                      message: s.signOutHint,
                      confirm: s.signOut,
                      icon: Icons.logout_rounded,
                    );
                    if (!ok || !context.mounted) return;
                    Navigator.of(context).pop();
                    auth.add(LoggedOut());
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Label extends StatelessWidget {
  const _Label({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(children: [
      Icon(icon, size: 16, color: p.inkFaint),
      const SizedBox(width: 6),
      Text(text, style: T.label(p)),
    ]);
  }
}
