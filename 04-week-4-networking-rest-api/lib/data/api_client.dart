import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Base URL bisa diganti saat uji (URL salah / mock server lokal):
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080`
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://jsonplaceholder.typicode.com',
);

Dio createDio({String baseUrl = apiBaseUrl}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Accept': 'application/json'},
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: false,
        logPrint: (line) => debugPrint('$line'),
      ),
    );
  }
  return dio;
}
