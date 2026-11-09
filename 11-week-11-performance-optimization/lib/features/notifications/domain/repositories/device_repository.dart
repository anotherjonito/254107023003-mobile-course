import '../../../../core/failures.dart';

/// Registrasi token perangkat ke backend (pesan personal).
abstract interface class DeviceRepository {
  /// `null` berarti berhasil.
  Future<Failure?> register(String fcmToken);

  Future<Failure?> unregister(String fcmToken);
}
