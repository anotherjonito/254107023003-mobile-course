import 'package:dio/dio.dart';

import '../../../../core/failures.dart';
import '../../../../shared/network/dio_failure.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';
import '../models/announcement_model.dart';

class AnnouncementRepositoryImpl implements AnnouncementRepository {
  AnnouncementRepositoryImpl(this._dio);
  final Dio _dio;

  @override
  Future<({List<Announcement> items, Failure? failure})> fetchAll() async {
    try {
      final response = await _dio.get<Object?>('/announcements');
      final data = response.data;
      if (data is! List) throw const FormatException('Respons bukan array');
      final items = data
          .whereType<Map<String, dynamic>>()
          .map((json) => AnnouncementModel(json).toEntity())
          .toList();
      return (items: items, failure: null);
    } catch (e) {
      return (items: const <Announcement>[], failure: failureFromError(e));
    }
  }

  @override
  Future<({Announcement? item, Failure? failure})> fetchById(int id) async {
    try {
      final response = await _dio.get<Object?>('/announcements/$id');
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Respons bukan objek');
      }
      return (item: AnnouncementModel(data).toEntity(), failure: null);
    } catch (e) {
      return (item: null, failure: failureFromError(e));
    }
  }
}
