import 'package:campus_architecture/core/failures.dart';
import 'package:campus_architecture/features/auth/domain/repositories/auth_repository.dart';
import 'package:campus_architecture/features/auth/domain/usecases/login.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.failure});
  final Failure? failure;
  final calls = <String>[];

  @override
  Future<bool> hasSession() async => false;

  @override
  Future<Failure?> login({
    required String email,
    required String password,
  }) async {
    calls.add(email);
    return failure;
  }

  @override
  Future<void> logout() async {}
}

void main() {
  test('email tidak valid ditolak tanpa memanggil repository', () async {
    final repo = FakeAuthRepository();

    final failure = await Login(repo)
        .call(email: 'joni', password: 'rahasia123');

    expect(failure, isA<ValidationFailure>());
    expect(repo.calls, isEmpty);
  });

  test('kata sandi < 6 karakter ditolak', () async {
    final repo = FakeAuthRepository();

    final failure = await Login(repo).call(email: 'a@b.co', password: '12345');

    expect(failure?.message, 'Kata sandi minimal 6 karakter');
    expect(repo.calls, isEmpty);
  });

  test('input valid diteruskan ke repository dengan email dipangkas', () async {
    final repo = FakeAuthRepository();

    final failure = await Login(repo)
        .call(email: '  joni@kampus.ac.id ', password: 'rahasia123');

    expect(failure, isNull);
    expect(repo.calls, ['joni@kampus.ac.id']);
  });

  test('failure dari repository diteruskan apa adanya', () async {
    final repo = FakeAuthRepository(failure: const NetworkFailure());

    final failure = await Login(repo).call(email: 'a@b.co', password: '123456');

    expect(failure, isA<NetworkFailure>());
  });
}
