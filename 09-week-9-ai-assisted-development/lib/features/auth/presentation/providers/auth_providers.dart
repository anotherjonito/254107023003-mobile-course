import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/session_inspector_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/session_inspector.dart';
import '../../domain/usecases/login.dart';

// Satu-satunya tempat wiring DI fitur auth.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(mockAuthApiProvider),
    ref.watch(tokenStoreProvider),
  ),
);

final loginUseCaseProvider = Provider<Login>(
  (ref) => Login(ref.watch(authRepositoryProvider)),
);

final sessionInspectorProvider = Provider<SessionInspector>(
  (ref) => SessionInspectorImpl(ref.watch(tokenStoreProvider)),
);

class AuthNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    // Refresh gagal di interceptor → sinyal naik → status dihitung ulang.
    ref.watch(sessionExpiredProvider);
    return ref.watch(authRepositoryProvider).hasSession();
  }

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    final failure = await ref
        .read(loginUseCaseProvider)
        .call(email: email, password: password);
    state = failure == null
        ? const AsyncData(true)
        : AsyncError(failure, StackTrace.current);
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    ref.invalidateSelf();
  }
}

final authStateProvider = AsyncNotifierProvider<AuthNotifier, bool>(
  AuthNotifier.new,
  retry: (retryCount, error) => null,
);
