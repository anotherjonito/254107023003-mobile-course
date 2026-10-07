import 'dart:math';

class AuthSession {
  const AuthSession({required this.access, required this.refresh});
  final String access;
  final String refresh;
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Token tiruan berformat `mock-<jenis>.<expiryMillis>.<nonce>`.
/// Menyimpan waktu kedaluwarsa agar alur refresh bisa didemokan. Di produksi
/// token diverifikasi server, bukan di-parse oleh aplikasi.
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

/// Mock yang siap diganti: titik login di bawah ini yang nanti diganti
/// `FirebaseAuth.instance.signInWithEmailAndPassword` atau backend kampus.
class AuthRepository {
  AuthRepository({
    DateTime Function()? clock,
    this.accessTtl = const Duration(minutes: 15),
    this.refreshTtl = const Duration(days: 7),
    this.latency = const Duration(milliseconds: 500),
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final Duration accessTtl;
  final Duration refreshTtl;
  final Duration latency;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    if (!_emailPattern.hasMatch(email.trim()) || password.length < 6) {
      throw const AuthException('Email atau kata sandi tidak valid');
    }
    final now = _clock();
    return AuthSession(
      access: MockToken.issue('access', now.add(accessTtl)),
      refresh: MockToken.issue('refresh', now.add(refreshTtl)),
    );
  }

  Future<String> refresh(String refreshToken) async {
    await Future<void>.delayed(latency);
    if (!MockToken.isValid(refreshToken, _clock(), kind: 'refresh')) {
      throw const AuthException('Refresh token kedaluwarsa');
    }
    return MockToken.issue('access', _clock().add(accessTtl));
  }
}
