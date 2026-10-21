import 'package:campus_architecture/app/router.dart';
import 'package:campus_architecture/features/notifications/data/push_service.dart';
import 'package:campus_architecture/features/notifications/domain/repositories/device_repository.dart';
import 'package:campus_architecture/features/notifications/presentation/providers/notification_providers.dart';
import 'package:campus_architecture/main.dart';
import 'package:campus_architecture/shared/mock/mock_auth_api.dart';
import 'package:campus_architecture/shared/mock/mock_campus_backend.dart';
import 'package:campus_architecture/shared/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class NoopDeviceRepository implements DeviceRepository {
  @override
  Future<Never?> register(String fcmToken) async => null;

  @override
  Future<Never?> unregister(String fcmToken) async => null;
}

Widget testApp() => ProviderScope(
  overrides: [
    mockAuthApiProvider.overrideWithValue(MockAuthApi(latency: Duration.zero)),
    mockBackendProvider.overrideWithValue(
      MockCampusBackend(latency: Duration.zero),
    ),
    pushServiceProvider.overrideWithValue(
      PushService(onRoute: (_) {}, devices: NoopDeviceRepository.new),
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

    expect(find.byKey(const Key('login-button')), findsOneWidget);
    expect(find.text('Pengumuman kampus'), findsNothing);
  });

  testWidgets('login → daftar → detail → logout (perilaku sama Minggu 6)', (
    tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await login(tester);

    expect(find.text('Pengumuman kampus'), findsOneWidget);
    await tester.tap(find.text('Jadwal kuliah berubah'));
    await tester.pumpAndSettle();
    expect(find.text('Pengumuman #3'), findsOneWidget);
    expect(find.text('Diterbitkan 30/09/2026 ${_localTime()}'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Keluar'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login-button')), findsOneWidget);
  });

  testWidgets('deep link saat logout → login → detail, back ke daftar', (
    tester,
  ) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(CampusApp)),
    );

    container.read(routerProvider).go('/pengumuman/3');
    await tester.pumpAndSettle();
    await login(tester);
    expect(find.text('Pengumuman #3'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Pengumuman kampus'), findsOneWidget);
  });
}

/// published_at 2026-09-30T06:15:00Z dalam zona waktu mesin test.
String _localTime() {
  final local = DateTime.utc(2026, 9, 30, 6, 15).toLocal();
  return '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}
