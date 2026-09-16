import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week3_navigation/main.dart';

Future<void> addTodo(WidgetTester tester, String title) async {
  await tester.tap(find.byIcon(Icons.add));
  await tester.pumpAndSettle();
  await tester.enterText(find.byType(TextField), title);
  await tester.tap(find.text('Tambah'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menambah tugas baru', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    expect(find.text('Belum ada tugas'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Kerjakan PR minggu 3');
    await tester.tap(find.text('Tambah'));
    // pump() saja tidak cukup: dialog masih beranimasi keluar sehingga
    // TextField berisi teks yang sama ikut ditemukan.
    await tester.pumpAndSettle();

    expect(find.text('Kerjakan PR minggu 3'), findsOneWidget);
  });

  testWidgets('judul kosong tidak menambah tugas', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));

    await addTodo(tester, '   ');

    expect(find.text('Belum ada tugas'), findsOneWidget);
  });

  testWidgets('centang, filter Aktif/Selesai, lalu hapus', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await addTodo(tester, 'Baca materi GoRouter');
    await addTodo(tester, 'Latihan Riverpod');

    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();

    await tester.tap(find.text('Aktif'));
    await tester.pump();
    expect(find.text('Baca materi GoRouter'), findsNothing);
    expect(find.text('Latihan Riverpod'), findsOneWidget);

    await tester.tap(find.text('Selesai').first);
    await tester.pump();
    expect(find.text('Baca materi GoRouter'), findsOneWidget);
    expect(find.text('Latihan Riverpod'), findsNothing);

    await tester.tap(find.byTooltip('Hapus Baca materi GoRouter'));
    await tester.pump();
    expect(find.text('Tidak ada tugas pada filter ini'), findsOneWidget);
  });
}
