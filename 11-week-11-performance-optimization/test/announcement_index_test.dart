import 'package:campus_performance/features/announcements/domain/announcement_index.dart';
import 'package:campus_performance/features/announcements/domain/entities/announcement.dart';
import 'package:campus_performance/features/announcements/domain/search_announcements.dart';
import 'package:flutter_test/flutter_test.dart';

Announcement item(int id, String title, String body) => Announcement(
  id: id,
  title: title,
  body: body,
  category: 'Akademik',
  publishedAt: DateTime(2026, 9, 28),
);

void main() {
  test('indeks memberi hasil yang sama dengan filter langsung', () {
    final items = [
      for (var i = 0; i < 300; i++)
        item(i + 1, 'Pengumuman $i', i % 5 == 0 ? 'Lab $i' : 'Catatan $i'),
    ];
    final index = AnnouncementIndex(items);

    for (final query in ['lab', 'PENGUMUMAN 12', 'zzz', '   ', 'catatan 7']) {
      expect(
        index.find(query).map((a) => a.id),
        filterAnnouncements(items, query).map((a) => a.id),
        reason: query,
      );
    }
  });

  test('membangun indeks sekali, lalu mencari berulang, tetap cocok', () {
    final items = [
      item(1, 'Seminar keamanan', 'Aula'),
      item(2, 'Lab', 'praktikum'),
    ];
    final index = AnnouncementIndex(items);

    expect(index.find('seminar').single.id, 1);
    expect(index.find('LAB').single.id, 2);
    expect(index.find(''), items);
  });

  test('pengukuran: indeks sekali lalu 200 pencarian vs filter ulang', () {
    final items = [
      for (var i = 0; i < 2000; i++)
        item(i + 1, 'Pengumuman $i', i % 4 == 0 ? 'lab $i' : 'catatan'),
    ];
    final clock = Stopwatch()..start();
    for (var i = 0; i < 200; i++) {
      filterAnnouncements(items, 'lab');
    }
    final directUs = clock.elapsedMicroseconds;
    final index = AnnouncementIndex(items);
    clock
      ..reset()
      ..start();
    for (var i = 0; i < 200; i++) {
      index.find('lab');
    }
    final indexedUs = clock.elapsedMicroseconds;
    // ignore: avoid_print
    print('MEASURE direct_us=$directUs indexed_us=$indexedUs');
    expect(index.find('lab'), isNotEmpty);
    expect(indexedUs, lessThan(directUs));
  });
}
