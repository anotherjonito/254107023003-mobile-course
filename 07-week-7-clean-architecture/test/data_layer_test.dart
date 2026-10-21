import 'package:campus_architecture/core/failures.dart';
import 'package:campus_architecture/features/announcements/data/repositories/announcement_repository_impl.dart';
import 'package:campus_architecture/shared/mock/mock_auth_api.dart';
import 'package:campus_architecture/shared/mock/mock_campus_backend.dart';
import 'package:campus_architecture/shared/network/api_client.dart';
import 'package:campus_architecture/shared/storage/token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 10, 1, 8);
  final past = now.subtract(const Duration(minutes: 1));
  final future = now.add(const Duration(days: 7));

  late TokenStore store;
  late int refreshCalls;
  late int expiredCalls;
  late Dio dio;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    store = TokenStore();
    refreshCalls = 0;
    expiredCalls = 0;
    final api = MockAuthApi(clock: () => now, latency: Duration.zero);
    dio = buildApiClient(
      store,
      refreshAccess: (token) {
        refreshCalls++;
        return api.refresh(token);
      },
      baseUrl: 'https://campus.mock',
      adapter: MockCampusBackend(clock: () => now, latency: Duration.zero),
      onSessionExpired: () => expiredCalls++,
    );
  });

  group('api_client (interceptor)', () {
    test('401 → refresh sekali → request diulang', () async {
      await store.save(
        access: MockToken.issue('access', past),
        refresh: MockToken.issue('refresh', future),
      );

      final response = await dio.get<Object?>('/announcements');

      expect(response.statusCode, 200);
      expect(refreshCalls, 1);
    });

    test('dua 401 bersamaan hanya satu refresh', () async {
      await store.save(
        access: MockToken.issue('access', past),
        refresh: MockToken.issue('refresh', future),
      );

      await Future.wait([
        dio.get<Object?>('/announcements'),
        dio.get<Object?>('/announcements/3'),
      ]);

      expect(refreshCalls, 1);
    });
  });

  group('AnnouncementRepositoryImpl → Failure', () {
    test('sukses dipetakan ke entity', () async {
      await store.save(
        access: MockToken.issue('access', future),
        refresh: MockToken.issue('refresh', future),
      );

      final result = await AnnouncementRepositoryImpl(dio).fetchAll();

      expect(result.failure, isNull);
      expect(result.items.length, 5);
      expect(result.items[2].title, 'Jadwal kuliah berubah');
    });

    test('404 menjadi NotFoundFailure', () async {
      await store.save(
        access: MockToken.issue('access', future),
        refresh: MockToken.issue('refresh', future),
      );

      final result = await AnnouncementRepositoryImpl(dio).fetchById(99);

      expect(result.item, isNull);
      expect(result.failure, isA<NotFoundFailure>());
    });

    test('refresh mati menjadi SessionExpiredFailure + sesi dihapus', () async {
      await store.save(
        access: MockToken.issue('access', past),
        refresh: MockToken.issue('refresh', past),
      );

      final result = await AnnouncementRepositoryImpl(dio).fetchAll();

      expect(result.failure, isA<SessionExpiredFailure>());
      expect(await store.readAccess(), isNull);
      expect(expiredCalls, 1);
    });
  });
}
