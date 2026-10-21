import 'dart:math';

class AuthTokens {
  const AuthTokens({required this.access, required this.refresh});
  final String access;
  final String refresh;
}

class MockAuthException implements Exception {
  const MockAuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Token tiruan `mock-<jenis>.<expiryMillis>.<nonce>` agar alur refresh bisa
/// didemokan. Di produksi token diverifikasi server, bukan di-parse aplikasi.
abstract final class MockToken {
  static final _random = Random.secure();

  static String issue(String kind, DateTime expiry) {
    final nonce = List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    return 'mock-$kind.${expiry.millisecondsSinceEpoch}.$nonce';
  }

  static DateTime? expiryOf(String? token) {
    final parts = token?.split('.');
    if (parts == null || parts.length != 3) return null;
    final millis = int.tryParse(parts[1]);
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  static bool isValid(String? token, DateTime now, {required String kind}) {
    if (token == null || !token.startsWith('mock-$kind.')) return false;
    final expiry = expiryOf(token);
    return expiry != null && expiry.isAfter(now);
  }
}

/// Server auth tiruan. Titik yang nanti diganti Firebase Auth / API kampus.
class MockAuthApi {
  MockAuthApi({
    DateTime Function()? clock,
    this.accessTtl = const Duration(minutes: 15),
    this.refreshTtl = const Duration(days: 7),
    this.latency = const Duration(milliseconds: 500),
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final Duration accessTtl;
  final Duration refreshTtl;
  final Duration latency;

  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    if (password.length < 6) {
      throw const MockAuthException('Email atau kata sandi salah');
    }
    final now = _clock();
    return AuthTokens(
      access: MockToken.issue('access', now.add(accessTtl)),
      refresh: MockToken.issue('refresh', now.add(refreshTtl)),
    );
  }

  Future<String> refresh(String refreshToken) async {
    await Future<void>.delayed(latency);
    if (!MockToken.isValid(refreshToken, _clock(), kind: 'refresh')) {
      throw const MockAuthException('Refresh token kedaluwarsa');
    }
    return MockToken.issue('access', _clock().add(accessTtl));
  }
}
