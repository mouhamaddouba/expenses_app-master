// Renders screenshots of the app with the built-in demo backend.
//
//   flutter test tool/screenshots_test.dart
//
// PNG files are written to build/screenshots/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:expenses_app/core/app_settings.dart';
import 'package:expenses_app/injection_container.dart';
import 'package:expenses_app/presenter/pages/home/receipts_tab.dart';
import 'package:expenses_app/presenter/pages/home/widgets/receipt_tile.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/support.dart';

void main() {
  final rootKey = GlobalKey();

  Future<void> shot(WidgetTester t, String name, {int frames = 40}) async {
    await settle(t, frames);
    await t.runAsync(() async {
      final boundary = rootKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      File('build/screenshots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  testWidgets('screenshots', (t) async {
    await t.runAsync(loadFonts);
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);

    await bootApp(t, wrap: (app) => RepaintBoundary(key: rootKey, child: app));
    await shot(t, '02_login', frames: 30);

    await t.tap(find.text('جرّب الحساب التجريبي'));
    await settle(t, 30);
    await t.tap(find.text('تسجيل الدخول'));
    await shot(t, '03_overview', frames: 70);

    await t.drag(find.byType(ListView).at(1), const Offset(0, -520));
    await shot(t, '04_overview_rhythm');
    await t.drag(find.byType(ListView).at(1), const Offset(0, -700));
    await shot(t, '05_overview_latest');

    await t.tap(find.text('الإيصالات').first);
    await shot(t, '06_receipts');

    await t.tap(find.byKey(const ValueKey('filter-prossing')));
    await shot(t, '07_receipts_in_review');
    await t.tap(find.byKey(const ValueKey('filter-all')));
    await settle(t);

    // Swipe to delete -> confirm sheet.
    await t.drag(find.byType(ReceiptTile).at(1), const Offset(300, 0));
    await shot(t, '08_delete_confirm');
    await t.tap(find.text('إلغاء'));
    await settle(t);

    await t.tap(find.byType(ReceiptTile).first);
    await shot(t, '09_detail');
    await t.drag(find.byType(ListView).last, const Offset(0, -520));
    await shot(t, '10_detail_journey');
    await t.tap(find.byIcon(Icons.arrow_forward_rounded));
    await settle(t);

    await t.tap(find.text('إيصال جديد').first);
    await shot(t, '11_capture');
    await t.tap(find.bySemanticsLabel('التقط'));
    await shot(t, '12_capture_review');
    await t.tap(find.text('ابعت الإيصال'));
    await shot(t, '13_capture_sent', frames: 60);
    await t.tap(find.text('رجوع للرئيسية'));
    await shot(t, '14_receipts_after_upload', frames: 60);

    await t.tap(find.byType(Hero).first);
    await shot(t, '15_profile');
    await t.tap(find.text('داكن'));
    await settle(t, 30);
    await t.tapAt(const Offset(195, 60));
    await settle(t, 30);
    await shot(t, '16_dark_receipts');
    await t.tap(find.text('هذا الشهر'));
    await settle(t, 20);
    await t.drag(find.byType(ListView).at(1), const Offset(0, 3000));
    await shot(t, '17_dark_overview', frames: 50);

    await sl<AppSettings>().setThemeMode(ThemeMode.light);
    await t.tap(find.text('تشرين الثاني'));
    await shot(t, '18_november', frames: 60);

    await sl<AppSettings>().setLocale(const Locale('en'));
    await shot(t, '19_english', frames: 50);
    await t.tap(find.text('Receipts').first);
    await shot(t, '20_english_receipts', frames: 40);
    expect(find.byType(ReceiptsTab), findsOneWidget);
  });

  testWidgets('splash', (t) async {
    await t.runAsync(loadFonts);
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await bootApp(t, frames: 0, wrap: (app) => RepaintBoundary(key: rootKey, child: app));
    await shot(t, '01_splash', frames: 18);
    await settle(t, 40);
  });
}
