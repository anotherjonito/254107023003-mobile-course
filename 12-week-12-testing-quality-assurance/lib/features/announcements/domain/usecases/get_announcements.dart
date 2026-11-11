import '../../../../core/failures.dart';
import '../entities/announcement.dart';
import '../repositories/announcement_repository.dart';

/// Aturan bisnis: hanya pengumuman yang bisa dibuka yang ditampilkan.
/// Model memberi id 0 / judul kosong untuk field yang hilang, dan rute
/// `/pengumuman/0` ditolak oleh `isKnownRoute`, jadi item seperti itu
/// disaring di sini, bukan di widget.
class GetAnnouncements {
  const GetAnnouncements(this._repository);
  final AnnouncementRepository _repository;

  Future<({List<Announcement> items, Failure? failure})> call() async {
    final result = await _repository.fetchAll();
    if (result.failure != null) return result;
    final valid = [
      for (final item in result.items)
        if (item.id > 0 && item.title.trim().isNotEmpty) item,
    ];
    return (items: valid, failure: null);
  }
}
