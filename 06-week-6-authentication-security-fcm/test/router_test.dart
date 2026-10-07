import 'package:campus_notify/data/auth_repository.dart';
import 'package:campus_notify/data/mock_campus_backend.dart';
import 'package:campus_notify/main.dart';
import 'package:campus_notify/messaging/push_service.dart';
import 'package:campus_notify/providers/announcement_providers.dart';
import 'package:campus_notify/providers/auth_provider.dart';
import 'package:campus_notify/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

Widget testApp() => ProviderScope(
  overrides: [
    authRepositoryProvider.overrideWithValue(
      AuthRepository(latency: Duration.zero),
    ),
    mockBackendProvider.overrideWithValue(
      MockCampusBackend(latency: Duration.zero),
    ),
    pushServiceProvider.overrideWithValue(
      PushService(
        onRoute: (_) {},
        registerToken: (_) async {},
        unregisterToken: (_) async {},
      ),
    ),
  ],
  child: const CampusApp(),
);

Future<void> login(WidgetTester tester) async {
  await tester.enterText(
    find.byKey(const Key('email-field')),
    'joni@kampus.ac.id',
  );
  await tester.enterText(find.byKey(const Key('password-field')), 'rahasia123');
  await tester.tap(find.byKey(const Key('login-button')));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('belum login selalu diarahkan ke /login', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();

    expect(find.text('Masuk'), findsWidgets);
    expect(find.text('Pengumuman kampus'), findsNothing);
  });

  testWidgets('validasi form login tampil sebelum request', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('login-button')));
    await tester.pump();

    expect(find.text('Masukkan email yang valid'), findsOneWidget);
    expect(find.text('Minimal 6 karakter'), findsOneWidget);
  });

  testWidgets('login → daftar pengumuman → detail → logout', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await login(tester);

    expect(find.text('Pengumuman kampus'), findsOneWidget);
    expect(find.text('Jadwal kuliah berubah'), findsOneWidget);

    await tester.tap(find.text('Jadwal kuliah berubah'));
    await tester.pumpAndSettle();
    expect(find.text('Pengumuman #3'), findsOneWidget);
    expect(
      find.text('Kelas Mobile pindah ke Ruang A2 jam 13.00.'),
      findsOneWidget,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-button')), findsOneWidget);
  });

  testWidgets(
    'deep link /pengumuman/3 saat logout → login → langsung ke detail',
    (tester) async {
      await tester.pumpWidget(testApp());
      await tester.pumpAndSettle();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(CampusApp)),
      );

      container.read(routerProvider).go('/pengumuman/3');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('login-button')), findsOneWidget);

      await login(tester);
      expect(find.text('Pengumuman #3'), findsOneWidget);
    },
  );

  testWidgets('back dari detail hasil notifikasi kembali ke daftar', (
    tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await login(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CampusApp)),
    );

    // Sama seperti onRoute dari notifikasi: router.go, bukan push.
    container.read(routerProvider).go('/pengumuman/3');
    await tester.pumpAndSettle();
    expect(find.text('Pengumuman #3'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Pengumuman kampus'), findsOneWidget);
  });
}
