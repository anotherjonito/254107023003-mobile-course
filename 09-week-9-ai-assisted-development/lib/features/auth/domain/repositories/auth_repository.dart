import '../../../../core/failures.dart';

abstract interface class AuthRepository {
  Future<bool> hasSession();

  /// `null` berarti berhasil.
  Future<Failure?> login({required String email, required String password});

  Future<void> logout();
}
