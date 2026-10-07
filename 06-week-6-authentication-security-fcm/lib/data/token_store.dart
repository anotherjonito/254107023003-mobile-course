import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Satu-satunya tempat token keluar-masuk. Disimpan di Keystore (Android)
/// lewat flutter_secure_storage, tidak pernah di SharedPreferences.
class TokenStore {
  TokenStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  Future<void> save({required String access, required String refresh}) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  Future<String?> readAccess() => _storage.read(key: _accessKey);
  Future<String?> readRefresh() => _storage.read(key: _refreshKey);

  Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}

/// Untuk tampilan/log: 12 karakter pertama saja.
String maskToken(String? token) {
  if (token == null || token.isEmpty) return '-';
  return token.length <= 12 ? '••••' : '${token.substring(0, 12)}…';
}
