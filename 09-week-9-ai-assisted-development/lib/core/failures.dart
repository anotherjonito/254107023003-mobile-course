/// Kegagalan domain: murni Dart, tanpa Flutter/Dio/plugin.
/// UI hanya menampilkan [message].
sealed class Failure implements Exception {
  const Failure(this.message);
  final String message;

  @override
  String toString() => message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Tidak ada koneksi internet.']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Koneksi lambat. Coba lagi.']);
}

class SessionExpiredFailure extends Failure {
  const SessionExpiredFailure([
    super.message = 'Sesi berakhir. Silakan masuk lagi.',
  ]);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Data tidak ditemukan.']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server kampus bermasalah.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Terjadi kesalahan. Coba lagi.']);
}

/// Pesan untuk UI dari error apa pun (exception mentah tidak ditampilkan).
String messageOf(Object error) =>
    error is Failure ? error.message : const UnknownFailure().message;
