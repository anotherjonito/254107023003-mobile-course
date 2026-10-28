import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock/mock_auth_api.dart';
import 'mock/mock_campus_backend.dart';
import 'network/api_client.dart';
import 'storage/token_store.dart';

/// Kosong = backend tiruan di memori. Backend nyata wajib HTTPS.
const campusApiUrl = String.fromEnvironment('CAMPUS_API');

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final mockAuthApiProvider = Provider<MockAuthApi>((ref) => MockAuthApi());

final mockBackendProvider = Provider<MockCampusBackend>(
  (ref) => MockCampusBackend(),
);

/// Naik setiap kali refresh token gagal; status login ikut dihitung ulang.
class SessionExpiredSignal extends Notifier<int> {
  @override
  int build() => 0;

  void fire() => state++;
}

final sessionExpiredProvider = NotifierProvider<SessionExpiredSignal, int>(
  SessionExpiredSignal.new,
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
    refreshAccess: ref.watch(mockAuthApiProvider).refresh,
    baseUrl: useMock ? 'https://campus.mock' : campusApiUrl,
    adapter: useMock ? ref.watch(mockBackendProvider) : null,
    onSessionExpired: () => ref.read(sessionExpiredProvider.notifier).fire(),
    onEvent: (event) => ref.read(sessionLogProvider.notifier).add(event),
  );
  ref.onDispose(dio.close);
  return dio;
});
