import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:responsive_dashboard/academic_overview_page.dart';
import 'package:responsive_dashboard/breakpoints.dart';
import 'package:responsive_dashboard/main.dart';
import 'package:responsive_dashboard/widgets/info_card.dart';

void setScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('Dashboard satu kolom di layar sempit', (tester) async {
    setScreen(tester, const Size(400, 800));
    await tester.pumpWidget(const DashboardApp());

    final cards = find.byType(InfoCard);
    expect(cards, findsNWidgets(6));
    final first = tester.getTopLeft(cards.at(0));
    final second = tester.getTopLeft(cards.at(1));
    expect(second.dx, first.dx);
    expect(second.dy, greaterThan(first.dy));
    expect(tester.getSize(cards.first).width, lessThan(kWideBreakpoint));
  });

  testWidgets('Dashboard dua kolom di layar lebar', (tester) async {
    setScreen(tester, const Size(1200, 800));
    await tester.pumpWidget(const DashboardApp());

    final cards = find.byType(InfoCard);
    final first = tester.getTopLeft(cards.at(0));
    final second = tester.getTopLeft(cards.at(1));
    expect(second.dy, first.dy);
    expect(second.dx, greaterThan(first.dx));
    expect(tester.getSize(cards.first).width, greaterThan(500));
  });

  testWidgets('Breakpoint 700 px: 699 satu kolom, 700 dua kolom', (
    tester,
  ) async {
    Future<int> columnsAt(double width) async {
      setScreen(tester, Size(width, 900));
      await tester.pumpWidget(const DashboardApp());
      final cards = find.byType(InfoCard);
      final sameRow =
          tester.getTopLeft(cards.at(0)).dy ==
          tester.getTopLeft(cards.at(1)).dy;
      return sameRow ? 2 : 1;
    }

    expect(await columnsAt(kWideBreakpoint - 1), 1);
    expect(await columnsAt(kWideBreakpoint), 2);
  });

  testWidgets('CupertinoSwitch mengganti tema terang ke gelap', (tester) async {
    setScreen(tester, const Size(400, 800));
    await tester.pumpWidget(const DashboardApp());

    Brightness brightness() =>
        Theme.of(tester.element(find.byType(AcademicOverviewPage))).brightness;

    expect(brightness(), Brightness.light);
    await tester.tap(find.byType(CupertinoSwitch));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
    expect(find.byIcon(Icons.dark_mode), findsOneWidget);
  });

  testWidgets('Teks diperbesar 200% tidak membuat layout overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    setScreen(tester, const Size(400, 800));
    await tester.pumpWidget(const DashboardApp());

    expect(tester.takeException(), isNull);
    expect(find.byType(InfoCard), findsNWidgets(6));
  });

  testWidgets('Label aksesibilitas tersedia untuk kartu dan toggle', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    setScreen(tester, const Size(400, 800));
    await tester.pumpWidget(const DashboardApp());

    expect(find.bySemanticsLabel(RegExp(r'^Kehadiran: 92%')), findsOneWidget);
    expect(find.bySemanticsLabel('Mode gelap'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Profil mahasiswa Joni Yoga Kusuma')),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
