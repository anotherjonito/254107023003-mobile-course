import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const longName =
    'Joni Yoga Kusuma — Pemrograman Mobile kelas TI-3F semester ganjil';

Widget nameRow({required bool expanded}) {
  const text = Text(longName);
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(
        width: 320,
        child: Row(
          children: [
            const CircleAvatar(child: Icon(Icons.person)),
            const SizedBox(width: 12),
            if (expanded) const Expanded(child: text) else text,
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('Warm-up: tanpa Expanded, teks panjang membuat Row overflow', (
    tester,
  ) async {
    await tester.pumpWidget(nameRow(expanded: false));

    final error = tester.takeException();
    expect(error, isA<FlutterError>());
    expect('$error', contains('overflowed'));
  });

  testWidgets('Warm-up: dengan Expanded, teks membungkus tanpa overflow', (
    tester,
  ) async {
    await tester.pumpWidget(nameRow(expanded: true));

    expect(tester.takeException(), isNull);
  });

  testWidgets('Expanded di Row dalam scroll horizontal gagal (lebar tak '
      'terbatas)', (tester) async {
    // Satu kesalahan layout memicu beberapa error lanjutan, jadi semuanya
    // dikumpulkan lalu error pertama yang diperiksa.
    final errors = <FlutterErrorDetails>[];
    final previousHandler = FlutterError.onError;
    FlutterError.onError = errors.add;
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [Expanded(child: Text('Kartu'))]),
          ),
        ),
      ),
    );
    FlutterError.onError = previousHandler;

    expect(errors, isNotEmpty);
    expect(
      errors.first.exceptionAsString(),
      contains('incoming width constraints are unbounded'),
    );
  });
}
