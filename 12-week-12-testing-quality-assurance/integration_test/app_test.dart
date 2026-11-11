import 'package:campus_qa/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('pengguna masuk lalu membuka pengumuman', (tester) async {
    await app.main();
    await tester.pumpAndSettle();

    if (find.byKey(const Key('login-button')).evaluate().isNotEmpty) {
      await tester.enterText(
        find.byKey(const Key('email-field')),
        'joni@kampus.ac.id',
      );
      await tester.enterText(
        find.byKey(const Key('password-field')),
        'rahasia123',
      );
      await tester.tap(find.byKey(const Key('login-button')));
      await tester.pumpAndSettle();
    }

    expect(find.text('Pengumuman kampus'), findsOneWidget);
    await tester.tap(find.text('Jadwal kuliah berubah'));
    await tester.pumpAndSettle();
    expect(find.text('Pengumuman #3'), findsOneWidget);
  });
}
