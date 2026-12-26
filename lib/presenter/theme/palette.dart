import 'package:material_ui/material_ui.dart';

/// "Washi ledger": warm paper, plum ink from the Baitoko logo, saffron for
/// money that came back, and soft stamp colors for each receipt status.
@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.paper,
    required this.surface,
    required this.surfaceHigh,
    required this.ink,
    required this.inkSoft,
    required this.inkFaint,
    required this.line,
    required this.plum,
    required this.plumDeep,
    required this.plumTint,
    required this.saffron,
    required this.saffronTint,
    required this.accept,
    required this.acceptTint,
    required this.waiting,
    required this.waitingTint,
    required this.reject,
    required this.rejectTint,
    required this.shadow,
    required this.isDark,
  });

  final Color paper;
  final Color surface;
  final Color surfaceHigh;
  final Color ink;
  final Color inkSoft;
  final Color inkFaint;
  final Color line;
  final Color plum;
  final Color plumDeep;
  final Color plumTint;
  final Color saffron;
  final Color saffronTint;
  final Color accept;
  final Color acceptTint;
  final Color waiting;
  final Color waitingTint;
  final Color reject;
  final Color rejectTint;
  final Color shadow;
  final bool isDark;

  static const light = Palette(
    paper: Color(0xFFF5F1EA),
    surface: Color(0xFFFFFDF9),
    surfaceHigh: Color(0xFFFFFFFF),
    ink: Color(0xFF221C26),
    inkSoft: Color(0xFF6D6571),
    inkFaint: Color(0xFFA79FAA),
    line: Color(0xFFE8E1D7),
    plum: Color(0xFF8E2468),
    plumDeep: Color(0xFF5E1645),
    plumTint: Color(0xFFF3E3EE),
    saffron: Color(0xFFEFA33A),
    saffronTint: Color(0xFFFCEFD9),
    accept: Color(0xFF3B8A66),
    acceptTint: Color(0xFFE2F0E8),
    waiting: Color(0xFFC98316),
    waitingTint: Color(0xFFFAEBD2),
    reject: Color(0xFFC4453B),
    rejectTint: Color(0xFFF8E0DD),
    shadow: Color(0x1A3A1830),
    isDark: false,
  );

  static const dark = Palette(
    paper: Color(0xFF16121A),
    surface: Color(0xFF211B25),
    surfaceHigh: Color(0xFF2A232F),
    ink: Color(0xFFF4EEF2),
    inkSoft: Color(0xFFB7AEB9),
    inkFaint: Color(0xFF7E7582),
    line: Color(0xFF342C38),
    plum: Color(0xFFE06AAF),
    plumDeep: Color(0xFFB0357F),
    plumTint: Color(0xFF3A2033),
    saffron: Color(0xFFF4B451),
    saffronTint: Color(0xFF3B2E1A),
    accept: Color(0xFF63BE91),
    acceptTint: Color(0xFF1D3328),
    waiting: Color(0xFFE9A640),
    waitingTint: Color(0xFF392B16),
    reject: Color(0xFFEF7A6F),
    rejectTint: Color(0xFF3D211F),
    shadow: Color(0x66000000),
    isDark: true,
  );

  @override
  Palette copyWith() => this;

  @override
  Palette lerp(Palette? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return Palette(
      paper: c(paper, other.paper),
      surface: c(surface, other.surface),
      surfaceHigh: c(surfaceHigh, other.surfaceHigh),
      ink: c(ink, other.ink),
      inkSoft: c(inkSoft, other.inkSoft),
      inkFaint: c(inkFaint, other.inkFaint),
      line: c(line, other.line),
      plum: c(plum, other.plum),
      plumDeep: c(plumDeep, other.plumDeep),
      plumTint: c(plumTint, other.plumTint),
      saffron: c(saffron, other.saffron),
      saffronTint: c(saffronTint, other.saffronTint),
      accept: c(accept, other.accept),
      acceptTint: c(acceptTint, other.acceptTint),
      waiting: c(waiting, other.waiting),
      waitingTint: c(waitingTint, other.waitingTint),
      reject: c(reject, other.reject),
      rejectTint: c(rejectTint, other.rejectTint),
      shadow: c(shadow, other.shadow),
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension PaletteX on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>() ?? Palette.light;
}
