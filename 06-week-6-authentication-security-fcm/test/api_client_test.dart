import 'package:campus_notify/data/api_client.dart';
import 'package:campus_notify/data/auth_repository.dart';
import 'package:campus_notify/data/mock_campus_backend.dart';
import 'package:campus_notify/data/token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class CountingAuthRepository extends AuthRepository {
  CountingAuthRepository({super.clock}) : super(latency: Duration.zero);
  int refreshCalls = 0;

  @override
  Future<String> refresh(String refreshToken) {
    refreshCalls++;
    return super.refresh(refreshToken);
  }
}

void main() {
  final now = DateTime(2026, 10, 1, 8);
  final past = now.subtract(const Duration(minutes: 1));
  final future = now.add(const Duration(days: 7));

  late TokenStore store;
  late CountingAuthRepository auth;
  late List<String> events;
  late int expiredCalls;
  late Dio dio;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    store = TokenStore();
    auth = CountingAuthRepository(clock: () => now);
    events = [];
    expiredCalls = 0;
    dio = buildApiClient(
      store,
      auth,
      baseUrl: 'https://campus.mock',
      adapter: MockCampusBackend(clock: () => now, latency: Duration.zero),
      onEvent: events.add,
      onSessionExpired: () => expiredCalls++,
    );
  });

  test('access kedaluwarsa: 401 → refresh sekali → request diulang', () async {
    await store.save(
      access: MockToken.issue('access', past),
      refresh: MockToken.issue('refresh', future),
    );

    final response = await dio.get<Object?>('/announcements');

    expect(response.statusCode, 200);
    expect(auth.refreshCalls, 1);
    expect(
      MockToken.isValid(await store.readAccess(), now, kind: 'access'),
      isTrue,
    );
    expect(events.last, contains('diulang sekali: berhasil'));
  });

  test('dua request 401 bersamaan hanya memicu satu refresh', () async {
    await store.save(
      access: MockToken.issue('access', past),
      refresh: MockToken.issue('refresh', future),
    );

    final results = await Future.wait([
      dio.get<Object?>('/announcements'),
      dio.get<Object?>('/announcements/3'),
    ]);

    expect(results.map((r) => r.statusCode), [200, 200]);
    expect(auth.refreshCalls, 1);
  });

  test('refresh ikut kedaluwarsa → token dihapus, paksa login ulang', () async {
    await store.save(
      access: MockToken.issue('access', past),
      refresh: MockToken.issue('refresh', past),
    );

    await expectLater(
      dio.get<Object?>('/announcements'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(await store.readAccess(), isNull);
    expect(await store.readRefresh(), isNull);
    expect(expiredCalls, 1);
  });

  test('404 tidak memicu refresh', () async {
    await store.save(
      access: MockToken.issue('access', future),
      refresh: MockToken.issue('refresh', future),
    );

    await expectLater(
      dio.get<Object?>('/announcements/99'),
      throwsA(isA<DioException>()),
    );
    expect(auth.refreshCalls, 0);
  });

  test('token FCM dikirim di body POST /devices, bukan di URL', () async {
    final backend = MockCampusBackend(clock: () => now, latency: Duration.zero);
    final client = buildApiClient(
      store,
      auth,
      baseUrl: 'https://campus.mock',
      adapter: backend,
    );
    await store.save(
      access: MockToken.issue('access', future),
      refresh: MockToken.issue('refresh', future),
    );

    final response = await client.post<Object?>(
      '/devices',
      data: {
        'fcm_token': 'fcm-token-sangat-panjang-123',
        'platform': 'android',
      },
    );

    expect(response.statusCode, 201);
    expect(response.requestOptions.uri.query, isEmpty);
    expect(backend.devices, contains('fcm-token-sangat-panjang-123'));
    expect(backend.log.single, isNot(contains('sangat-panjang-123')));
  });
}
