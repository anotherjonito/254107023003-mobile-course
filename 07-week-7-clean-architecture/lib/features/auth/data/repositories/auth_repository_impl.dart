import '../../../../core/failures.dart';
import '../../../../shared/mock/mock_auth_api.dart';
import '../../../../shared/network/dio_failure.dart';
import '../../../../shared/storage/token_store.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._store);

  final MockAuthApi _api;
  final TokenStore _store;

  @override
  Future<bool> hasSession() async => await _store.readAccess() != null;

  @override
  Future<Failure?> login({
    required String email,
    required String password,
  }) async {
    try {
      final tokens = await _api.login(email: email, password: password);
      await _store.save(access: tokens.access, refresh: tokens.refresh);
      return null;
    } on MockAuthException catch (e) {
      return ValidationFailure(e.message);
    } catch (e) {
      return failureFromError(e);
    }
  }

  @override
  Future<void> logout() => _store.clear();
}
