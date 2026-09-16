import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week3_navigation/pages/stats_page.dart';
import 'package:week3_navigation/providers/stats_provider.dart';
import 'package:week3_navigation/providers/todo_provider.dart';

/// Random palsu yang selalu mengembalikan nilai tertentu.
class FixedRandom implements Random {
  FixedRandom(this.values);
  final List<double> values;
  int _index = 0;

  @override
  double nextDouble() => values[min(_index++, values.length - 1)];

  @override
  bool nextBool() => throw UnimplementedError();

  @override
  int nextInt(int max) => throw UnimplementedError();
}

ProviderContainer containerWith(List<double> randomValues) =>
    ProviderContainer.test(
      overrides: [
        statsSimulatorProvider.overrideWithValue(
          StatsSimulator(
            random: FixedRandom(randomValues),
            delay: Duration.zero,
          ),
        ),
      ],
    );

void main() {
  test('nilai acak 0.29 (< 30%) menghasilkan error', () async {
    final container = containerWith([0.29]);

    expect(container.read(statsProvider).isLoading, isTrue);
    await expectLater(
      container.read(statsProvider.future),
      throwsA(isA<StatsException>()),
    );
    expect(container.read(statsProvider).hasError, isTrue);
  });

  test('nilai acak 0.30 tepat di batas menghasilkan data', () async {
    final container = containerWith([0.30]);
    container.read(todoListProvider.notifier).add('A');

    final stats = await container.read(statsProvider.future);
    expect(stats.total, 1);
    expect(stats.remaining, 1);
  });

  test('gagal sekali lalu retry (invalidate) berhasil', () async {
    final container = containerWith([0.1, 0.9]);

    await expectLater(
      container.read(statsProvider.future),
      throwsA(isA<StatsException>()),
    );
    container.invalidate(statsProvider);
    final stats = await container.read(statsProvider.future);
    expect(stats.total, 0);
  });

  test('saklar simulasi gagal memaksa error walau acak sukses', () async {
    final container = containerWith([0.99]);
    container.read(forceStatsFailureProvider.notifier).set(true);

    await expectLater(
      container.read(statsProvider.future),
      throwsA(isA<StatsException>()),
    );
  });

  testWidgets('StatsPage menampilkan loading, error + Coba lagi, lalu data', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          statsSimulatorProvider.overrideWithValue(
            StatsSimulator(
              random: FixedRandom([0.1, 0.9]),
              delay: const Duration(milliseconds: 100),
            ),
          ),
        ],
        child: const MaterialApp(home: StatsPage()),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Gagal memuat'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Total tugas'), findsOneWidget);
    expect(find.text('Tersisa'), findsOneWidget);

    // Refresh: data lama tetap tampil dengan indikator tipis, bukan layar kosong.
    await tester.tap(find.byTooltip('Muat ulang'));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Total tugas'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });
}
