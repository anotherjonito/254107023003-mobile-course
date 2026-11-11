import '../../../../core/failures.dart';
import '../entities/announcement.dart';

/// Kontrak di domain; implementasi Dio ada di layer data.
abstract interface class AnnouncementRepository {
  Future<({List<Announcement> items, Failure? failure})> fetchAll();

  Future<({Announcement? item, Failure? failure})> fetchById(int id);
}
