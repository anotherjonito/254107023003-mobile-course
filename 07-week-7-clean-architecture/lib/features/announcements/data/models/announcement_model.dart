import '../../domain/entities/announcement.dart';

/// Representasi JSON API. Mapping hanya terjadi di sini.
class AnnouncementModel {
  const AnnouncementModel(this.json);
  final Map<String, dynamic> json;

  Announcement toEntity() => Announcement(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    category: json['category'] as String? ?? 'Umum',
    publishedAt: DateTime.tryParse(json['published_at'] as String? ?? ''),
  );
}
