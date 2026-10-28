import 'package:dio/dio.dart';

import '../../../core/failures.dart';
import '../../../shared/network/dio_failure.dart';
import '../domain/repositories/device_repository.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  DeviceRepositoryImpl(this._dio);
  final Dio _dio;

  /// Token dikirim lewat body POST HTTPS, tidak lewat query URL.
  @override
  Future<Failure?> register(String fcmToken) async {
    try {
      await _dio.post<Object?>(
        '/devices',
        data: {'fcm_token': fcmToken, 'platform': 'android'},
      );
      return null;
    } catch (e) {
      return failureFromError(e);
    }
  }

  @override
  Future<Failure?> unregister(String fcmToken) async {
    try {
      await _dio.delete<Object?>('/devices', data: {'fcm_token': fcmToken});
      return null;
    } catch (e) {
      return failureFromError(e);
    }
  }
}
