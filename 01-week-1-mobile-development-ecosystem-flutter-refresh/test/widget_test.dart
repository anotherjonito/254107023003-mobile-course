import 'package:flutter_test/flutter_test.dart';

import 'package:profil_mahasiswa/main.dart';

void main() {
  testWidgets('Profil Joni tampil saat aplikasi dibuka', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Profil Mahasiswa'), findsOneWidget);
    expect(find.text('Joni Yoga Kusuma'), findsOneWidget);
    expect(find.text('NIM: 254107023003'), findsOneWidget);
    expect(find.text('Pemrograman Mobile - Minggu 1'), findsOneWidget);
  });
}
