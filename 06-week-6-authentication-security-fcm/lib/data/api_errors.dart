import 'package:dio/dio.dart';

import 'auth_repository.dart';

/// UI hanya menerima pesan, bukan exception mentah.
String apiErrorMessage(Object error) {
  if (error is AuthException) return error.message;
  if (error is DioException) {
    final status = error.response?.statusCode;
    if (status == 401) return 'Sesi berakhir. Silakan masuk lagi.';
    if (status == 403) return 'Akses ditolak.';
    if (status == 404) return 'Data tidak ditemukan.';
    if (status != null && status >= 500) return 'Server kampus bermasalah.';
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => 'Koneksi lambat. Coba lagi.',
      DioExceptionType.connectionError => 'Tidak ada koneksi internet.',
      _ => 'Permintaan gagal. Coba lagi.',
    };
  }
  return 'Terjadi kesalahan. Coba lagi.';
}
