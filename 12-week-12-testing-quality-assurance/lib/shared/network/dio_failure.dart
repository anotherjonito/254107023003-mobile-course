import 'package:dio/dio.dart';

import '../../core/failures.dart';

/// Batas data → domain: exception jaringan tidak pernah keluar dari layer data.
Failure failureFromError(Object error) {
  if (error is Failure) return error;
  if (error is DioException) {
    final status = error.response?.statusCode;
    if (status == 401) return const SessionExpiredFailure();
    if (status == 404) return const NotFoundFailure();
    if (status != null && status >= 500) return const ServerFailure();
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => const TimeoutFailure(),
      DioExceptionType.connectionError => const NetworkFailure(),
      _ => const UnknownFailure(),
    };
  }
  if (error is FormatException) {
    return const ServerFailure('Format data dari server tidak sesuai.');
  }
  return const UnknownFailure();
}
