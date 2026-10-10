import 'dart:async';

import 'package:dio/dio.dart';

import '../storage/token_store.dart';

/// Dio dengan header Bearer otomatis dan refresh token sekali saat 401.
///
/// - Beberapa request 401 bersamaan hanya memicu satu refresh.
/// - Request yang sudah diulang tidak di-refresh lagi (cegah loop).
/// - Refresh gagal → token dihapus dan [onSessionExpired] dipanggil.
Dio buildApiClient(
  TokenStore store, {
  required Future<String> Function(String refreshToken) refreshAccess,
  required String baseUrl,
  HttpClientAdapter? adapter,
  void Function()? onSessionExpired,
  void Function(String event)? onEvent,
}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;

  Future<String>? refreshing;
  Future<String> renew(String refreshToken) async {
    final renewed = await refreshAccess(refreshToken);
    await store.save(access: renewed, refresh: refreshToken);
    return renewed;
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final access = await store.readAccess();
        if (access != null) {
          options.headers['Authorization'] = 'Bearer $access';
        }
        handler.next(options);
      },
      onError: (e, handler) async {
        final retried = e.requestOptions.extra['retried'] == true;
        if (e.response?.statusCode != 401 || retried) return handler.next(e);

        final refreshToken = await store.readRefresh();
        if (refreshToken == null) {
          onSessionExpired?.call();
          return handler.next(e);
        }
        final String renewed;
        try {
          onEvent?.call('401 diterima → menukar refresh token');
          renewed = await (refreshing ??= renew(refreshToken)
              .whenComplete(() => refreshing = null));
        } catch (_) {
          await store.clear();
          onEvent?.call('Refresh gagal → sesi dihapus, kembali ke login');
          onSessionExpired?.call();
          return handler.next(e);
        }
        try {
          final options = e.requestOptions
            ..extra['retried'] = true
            ..headers['Authorization'] = 'Bearer $renewed';
          final response = await dio.fetch<dynamic>(options);
          onEvent?.call('Request ${options.path} diulang sekali: berhasil');
          return handler.resolve(response);
        } on DioException catch (retryError) {
          return handler.next(retryError);
        }
      },
    ),
  );
  return dio;
}
