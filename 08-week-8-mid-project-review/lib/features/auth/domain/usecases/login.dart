import '../../../../core/failures.dart';
import '../repositories/auth_repository.dart';

/// Use case karena ada aturan bisnis (validasi) sebelum memanggil server.
class Login {
  const Login(this._repository);
  final AuthRepository _repository;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<Failure?> call({
    required String email,
    required String password,
  }) async {
    final trimmed = email.trim();
    if (!_emailPattern.hasMatch(trimmed)) {
      return const ValidationFailure('Masukkan email yang valid');
    }
    if (password.length < 6) {
      return const ValidationFailure('Kata sandi minimal 6 karakter');
    }
    return _repository.login(email: trimmed, password: password);
  }
}
