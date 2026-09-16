import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week3_navigation/main.dart';
import 'package:week3_navigation/providers/stats_provider.dart';

void main() {
  testWidgets('tap tugas membuka /todo/:id dan tombol back kembali', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Baca dokumentasi');
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Baca dokumentasi'));
    await tester.pumpAndSettle();
    expect(find.text('Detail tugas 1'), findsOneWidget);
    expect(find.text('Anda membuka item dengan id: 1'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('ToDo Riverpod'), findsOneWidget);
  });

  testWidgets('path detail bisa dibuka langsung (deep link)', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MyApp(initialLocation: '/todo/42')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tugas dengan id 42 tidak ditemukan'), findsOneWidget);
  });

  testWidgets('NavigationBar pindah ke /stats dan state ToDo bertahan', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          statsSimulatorProvider.overrideWithValue(
            StatsSimulator(failureRate: 0, delay: Duration.zero),
          ),
        ],
        child: const MyApp(),
      ),
    );
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tugas bertahan');
    await tester.tap(find.text('Tambah'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Statistik'));
    await tester.pumpAndSettle();
    expect(find.text('Total tugas'), findsOneWidget);

    await tester.tap(find.text('ToDo'));
    await tester.pumpAndSettle();
    expect(find.text('Tugas bertahan'), findsOneWidget);
  });

  testWidgets('path tidak dikenal menampilkan halaman error', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MyApp(initialLocation: '/tidak-ada')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
  });
}
