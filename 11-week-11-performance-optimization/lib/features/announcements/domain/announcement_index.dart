import 'entities/announcement.dart';

/// Indeks pencarian: huruf kecil dihitung sekali saat daftar berubah,
/// bukan pada setiap ketukan.
class AnnouncementIndex {
  AnnouncementIndex(this.items)
    : _haystack = [
        for (final item in items) '${item.title}\n${item.body}'.toLowerCase(),
      ];

  final List<Announcement> items;
  final List<String> _haystack;

  List<Announcement> find(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return items;
    return [
      for (var i = 0; i < items.length; i++)
        if (_haystack[i].contains(needle)) items[i],
    ];
  }
}
