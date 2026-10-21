import 'entities/announcement.dart';

/// Menyaring judul dan isi tanpa memedulikan huruf besar/kecil.
/// Query kosong atau hanya spasi mengembalikan daftar asli.
List<Announcement> filterAnnouncements(List<Announcement> items, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return items;
  return [
    for (final item in items)
      if (item.title.toLowerCase().contains(needle) ||
          item.body.toLowerCase().contains(needle))
        item,
  ];
}
