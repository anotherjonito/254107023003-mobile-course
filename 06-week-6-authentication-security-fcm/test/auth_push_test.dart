import 'package:campus_notify/data/auth_repository.dart';
import 'package:campus_notify/data/token_store.dart';
import 'package:campus_notify/messaging/route_from_message.dart';
import 'package:campus_notify/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('routeFromMessage', () {
    test('menangani route kosong dan tanpa slash', () {
      expect(routeFromMessage({}), '/');
      expect(routeFromMessage({'route': 'pengumuman/3'}), '/pengumuman/3');
      expect(routeFromMessage({'route': '/pengumuman/3'}), '/pengumuman/3');
    });

    test('data payload membawa id pengumuman', () {
      const data = {'route': '/pengumuman/3', 'id': '3'};
      expect(data['id'], '3');
      expect(routeFromMessage(data), '/pengumuman/3');
    });

    test('rute luar / tak dikenal tidak dibuka (ke beranda)', () {
      expect(routeFromMessage({'route': 'https://evil.example/login'}), '/');
      expect(routeFromMessage({'route': '/admin'}), '/');
      expect(routeFromMessage({'route': '/pengumuman/0'}), '/');
      expect(routeFromMessage({'route': '/pengumuman/3/../../x'}), '/');
      expect(routeFromMessage({'route': 42}), '/');
    });
  });

  group('sesi', () {
    late ProviderContainer container;

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      container = ProviderContainer.test(
        overrides: [
          authRepositoryProvider.overrideWithValue(
            AuthRepository(latency: Duration.zero),
          ),
        ],
      );
    });

    test('belum ada token → belum login', () async {
      expect(await container.read(authStateProvider.future), isFalse);
    });

    test('login valid menyimpan access + refresh di secure storage', () async {
      await container.read(authStateProvider.future);
      await container
          .read(authStateProvider.notifier)
          .login('joni@student.polinema.ac.id', 'rahasia123');

      expect(container.read(authStateProvider).value, isTrue);
      final store = container.read(tokenStoreProvider);
      expect(await store.readAccess(), startsWith('mock-access.'));
      expect(await store.readRefresh(), startsWith('mock-refresh.'));
    });

    test('login tidak valid → AsyncError, token tidak tersimpan', () async {
      await container.read(authStateProvider.future);
      await container.read(authStateProvider.notifier).login('salah', '123');

      expect(container.read(authStateProvider).error, isA<AuthException>());
      expect(await container.read(tokenStoreProvider).readAccess(), isNull);
    });

    test('logout menghapus token dan status kembali belum login', () async {
      await container.read(authStateProvider.future);
      final notifier = container.read(authStateProvider.notifier);
      await notifier.login('a@b.co', 'rahasia123');
      await notifier.logout();

      expect(await container.read(authStateProvider.future), isFalse);
      expect(await container.read(tokenStoreProvider).readRefresh(), isNull);
    });
  });

  test('maskToken hanya menampilkan 12 karakter pertama', () {
    const token = 'abcdefghijklmnopqrstuvwxyz0123456789';
    expect(maskToken(token), 'abcdefghijkl…');
    expect(maskToken(null), '-');
  });
}
