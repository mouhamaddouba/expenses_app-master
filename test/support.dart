import 'dart:io';

import 'package:expenses_app/app.dart';
import 'package:expenses_app/core/app_settings.dart';
import 'package:expenses_app/injection_container.dart' as di;
import 'package:expenses_app/main.dart';
import 'package:expenses_app/presenter/pages/auth_gate.dart';
import 'package:expenses_app/presenter/pages/capture/capture_page.dart';
import 'package:expenses_app/presenter/pages/home/home_page.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A fixed "now" so data and screenshots are the same on every run.
final fixedNow = DateTime(2026, 12, 26, 10, 30);

Future<void> loadFonts() async {
  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      final bytes = File(f).readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
    }
    await loader.load();
  }

  await load('Alexandria', [
    'assets/fonts/Alexandria-Regular.ttf',
    'assets/fonts/Alexandria-Medium.ttf',
    'assets/fonts/Alexandria-SemiBold.ttf',
  ]);
  await load('IBM Plex Sans Arabic', [
    'assets/fonts/IBMPlexSansArabic-Light.ttf',
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ]);
  final sdk = Platform.environment['FLUTTER_ROOT'] ?? '/tmp/flutter_sdk/flutter';
  await load('MaterialIcons', ['$sdk/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

/// Boots the whole app with the built-in demo backend, in memory.
Future<void> bootApp(WidgetTester t,
    {Map<String, Object> prefs = const {}, Widget Function(Widget app)? wrap, int frames = 40}) async {
  SharedPreferences.setMockInitialValues(prefs);
  AuthGate.splashTime = const Duration(milliseconds: 1250);
  CapturePage.forceDemoCamera = true;
  HomePage.clock = () => fixedNow;
  await t.runAsync(() async {
    await Hive.close();
    await openStorage(inMemory: true);
    await di.init(useMock: true, mockLatency: const Duration(milliseconds: 120), clock: () => fixedNow);
    await di.sl<AppSettings>().load();
  });
  const app = ExpensesApp();
  await t.pumpWidget(wrap == null ? app : wrap(app));
  await settle(t, frames);
}

/// Lets animations and the demo backend's delay play out.
Future<void> settle(WidgetTester t, [int frames = 40]) async {
  for (var i = 0; i < frames; i++) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

Future<void> signInWithDemo(WidgetTester t) async {
  await t.tap(find.text('جرّب الحساب التجريبي'));
  await settle(t, 30);
  await t.tap(find.text('تسجيل الدخول'));
  await settle(t, 50);
}
