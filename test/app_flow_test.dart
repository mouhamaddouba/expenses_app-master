import 'package:expenses_app/presenter/blocs/month/month_bloc.dart';
import 'package:expenses_app/presenter/pages/home/home_page.dart';
import 'package:expenses_app/presenter/pages/home/receipts_tab.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:expenses_app/presenter/pages/home/widgets/receipt_tile.dart';
import 'package:expenses_app/presenter/pages/login/login_page.dart';
import 'package:expenses_app/presenter/pages/receipt/receipt_detail_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support.dart';

void main() {
  testWidgets('sign in, browse, delete, add a receipt, sign out', (t) async {
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);

    await bootApp(t);
    expect(find.byType(LoginPage), findsOneWidget);

    // Wrong password shows the message.
    await t.enterText(find.byType(TextFormField).at(0), 'demo@baitoko.app');
    await t.enterText(find.byType(TextFormField).at(1), 'nope-nope');
    await t.tap(find.text('تسجيل الدخول'));
    await settle(t);
    expect(find.text('البريد أو كلمة السر غلط'), findsOneWidget);

    await signInWithDemo(t);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Hana'), findsOneWidget);
    expect(find.text('مجموع المطالبات'), findsOneWidget);

    // Receipts tab.
    await t.tap(find.text('الإيصالات').first);
    await settle(t);
    final tiles = find.byType(ReceiptTile);
    expect(tiles, findsWidgets);
    int count() => BlocProvider.of<MonthBloc>(t.element(find.byType(ReceiptsTab))).state.receipts.length;
    final before = count();

    // Open one, then delete it from the detail page.
    await t.tap(tiles.first);
    await settle(t);
    expect(find.byType(ReceiptDetailPage), findsOneWidget);
    await t.scrollUntilVisible(find.text('حذف الإيصال'), 200, scrollable: find.byType(Scrollable).last);
    await t.tap(find.text('حذف الإيصال'));
    await settle(t);
    await t.tap(find.text('احذف'));
    await settle(t, 60);
    expect(find.byType(ReceiptDetailPage), findsNothing);
    expect(count(), before - 1);

    // Add a receipt with the demo camera.
    await t.tap(find.text('إيصال جديد').first);
    await settle(t);
    await t.tap(find.bySemanticsLabel('التقط'));
    await settle(t);
    expect(find.text('راجع الإيصال'), findsOneWidget);
    await t.tap(find.text('ابعت الإيصال'));
    await settle(t, 60);
    expect(find.text('وصل الإيصال للمحاسبة'), findsWidgets);
    await t.tap(find.text('رجوع للرئيسية'));
    await settle(t, 60);
    expect(count(), before);

    // Sign out from the profile sheet.
    await t.tap(find.byType(Hero).first);
    await settle(t);
    await t.scrollUntilVisible(find.text('تسجيل الخروج'), 200, scrollable: find.byType(Scrollable).last);
    await t.tap(find.text('تسجيل الخروج'));
    await settle(t);
    await t.tap(find.text('تسجيل الخروج').last);
    await settle(t, 60);
    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('earlier months load and English works', (t) async {
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);

    await bootApp(t, prefs: {'language': 'en'});
    await t.tap(find.text('Use the demo account'));
    await settle(t, 30);
    await t.tap(find.text('Sign in'));
    await settle(t, 50);
    expect(find.text('Total claimed'), findsOneWidget);
    await t.tap(find.text('November'));
    await settle(t, 50);
    expect(find.textContaining('November 2026'), findsOneWidget);
  });
}
