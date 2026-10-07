import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api_client.dart';
import '../data/auth_repository.dart';
import '../data/mock_campus_backend.dart';
import '../data/token_store.dart';

/// Kosong = backend tiruan di memori. Backend nyata wajib HTTPS.
const campusApiUrl = String.fromEnvironment('CAMPUS_API');

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(),
);

final mockBackendProvider = Provider<MockCampusBackend>(
  (ref) => MockCampusBackend(),
);

/// Catatan kejadian sesi (refresh, logout paksa) untuk halaman Notifikasi.
class SessionLogNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void add(String event) => state = [event, ...state].take(8).toList();
}

final sessionLogProvider = NotifierProvider<SessionLogNotifier, List<String>>(
  SessionLogNotifier.new,
);

final dioProvider = Provider<Dio>((ref) {
  final useMock = campusApiUrl.isEmpty;
  if (!useMock && Uri.tryParse(campusApiUrl)?.scheme != 'https') {
    throw StateError('CAMPUS_API harus memakai HTTPS');
  }
  final dio = buildApiClient(
    ref.watch(tokenStoreProvider),
    ref.watch(authRepositoryProvider),
    baseUrl: useMock ? 'https://campus.mock' : campusApiUrl,
    adapter: useMock ? ref.watch(mockBackendProvider) : null,
    onSessionExpired: () => ref.invalidate(authStateProvider),
    onEvent: (event) => ref.read(sessionLogProvider.notifier).add(event),
  );
  ref.onDispose(dio.close);
  return dio;
});

class AuthNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final token = await ref.watch(tokenStoreProvider).readAccess();
    return token != null;
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final session = await ref
          .read(authRepositoryProvider)
          .login(email: email, password: password);
      await ref
          .read(tokenStoreProvider)
          .save(access: session.access, refresh: session.refresh);
      return true;
    });
  }

  Future<void> logout() async {
    await ref.read(tokenStoreProvider).clear();
    ref.invalidateSelf();
  }
}

final authStateProvider = AsyncNotifierProvider<AuthNotifier, bool>(
  AuthNotifier.new,
  retry: (retryCount, error) => null,
);
