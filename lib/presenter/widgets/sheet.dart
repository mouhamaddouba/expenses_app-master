import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../motion/routes.dart';
import '../theme/app_theme.dart';
import '../theme/palette.dart';
import 'buttons.dart';

/// Body of every bottom sheet: grabber, rounded top, safe bottom.
class SheetFrame extends StatelessWidget {
  const SheetFrame({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(22, 10, 22, 22)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: padding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 5,
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(color: p.line, borderRadius: BorderRadius.circular(9)),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks before something that can't be undone. Returns true on confirm.
Future<bool> confirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
  required IconData icon,
  bool danger = true,
}) async {
  final result = await showFluidSheet<bool>(
    context,
    builder: (context) {
      final p = context.palette;
      final s = S.of(context);
      final color = danger ? p.reject : p.plum;
      return SheetFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(color: danger ? p.rejectTint : p.plumTint, shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 30),
              ),
            ),
            const SizedBox(height: 16),
            Text(title, textAlign: TextAlign.center, style: T.title(p)),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center, style: T.label(p)),
            const SizedBox(height: 24),
            PrimaryButton(label: confirm, color: color, onTap: () => Navigator.pop(context, true)),
            const SizedBox(height: 10),
            SoftButton(label: s.cancel, onTap: () => Navigator.pop(context, false)),
          ],
        ),
      );
    },
  );
  return result ?? false;
}
