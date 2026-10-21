import '../../../../core/format.dart';
import '../../../../shared/mock/mock_auth_api.dart';
import '../../../../shared/storage/token_store.dart';
import '../../domain/entities/session_info.dart';
import '../../domain/repositories/session_inspector.dart';

class SessionInspectorImpl implements SessionInspector {
  SessionInspectorImpl(this._store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final TokenStore _store;
  final DateTime Function() _clock;

  @override
  Future<SessionInfo?> inspect() async {
    final access = await _store.readAccess();
    final refresh = await _store.readRefresh();
    if (access == null || refresh == null) return null;
    return SessionInfo(
      accessPreview: maskToken(access),
      accessExpiry: MockToken.expiryOf(access),
      refreshPreview: maskToken(refresh),
      refreshExpiry: MockToken.expiryOf(refresh),
    );
  }

  @override
  Future<void> expireForDemo({required bool refreshToo}) async {
    final refresh = await _store.readRefresh();
    if (refresh == null) return;
    final past = _clock().subtract(const Duration(minutes: 1));
    await _store.save(
      access: MockToken.issue('access', past),
      refresh: refreshToo ? MockToken.issue('refresh', past) : refresh,
    );
  }
}
