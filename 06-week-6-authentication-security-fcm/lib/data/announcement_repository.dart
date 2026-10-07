import 'package:dio/dio.dart';

import '../models/announcement.dart';

class AnnouncementRepository {
  AnnouncementRepository(this._dio);
  final Dio _dio;

  Future<List<Announcement>> fetchAnnouncements() async {
    final response = await _dio.get<Object?>('/announcements');
    final data = response.data;
    if (data is! List) throw const FormatException('Respons bukan array');
    return data
        .whereType<Map<String, dynamic>>()
        .map(Announcement.fromJson)
        .toList();
  }

  Future<Announcement> fetchAnnouncement(int id) async {
    final response = await _dio.get<Object?>('/announcements/$id');
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons bukan objek');
    }
    return Announcement.fromJson(data);
  }

  /// Token FCM dikirim lewat body POST HTTPS, tidak lewat query URL.
  Future<void> registerDevice(String fcmToken) => _dio.post<Object?>(
    '/devices',
    data: {'fcm_token': fcmToken, 'platform': 'android'},
  );

  Future<void> unregisterDevice(String fcmToken) =>
      _dio.delete<Object?>('/devices', data: {'fcm_token': fcmToken});
}
