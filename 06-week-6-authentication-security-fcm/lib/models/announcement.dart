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

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    category: json['category'] as String? ?? 'Umum',
    publishedAt: DateTime.tryParse(json['published_at'] as String? ?? ''),
  );
}
