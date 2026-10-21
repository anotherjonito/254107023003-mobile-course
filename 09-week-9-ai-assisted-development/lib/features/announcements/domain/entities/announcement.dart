/// Entity murni: tanpa fromJson/toJson (mapping ada di model layer data).
class Announcement {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.category,
    required this.publishedAt,
  });

  final int id;
  final String title;
  final String body;
  final String category;
  final DateTime? publishedAt;
}
