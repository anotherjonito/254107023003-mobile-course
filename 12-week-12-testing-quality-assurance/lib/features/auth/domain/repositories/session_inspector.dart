import '../entities/session_info.dart';

/// Dipisah dari [AuthRepository] (interface segregation): hanya halaman
/// debug sesi yang butuh melihat/mengubah masa berlaku token.
abstract interface class SessionInspector {
  Future<SessionInfo?> inspect();

  /// Khusus demo: membuat token kedaluwarsa untuk membuktikan alur refresh.
  Future<void> expireForDemo({required bool refreshToo});
}
