import 'package:campus_performance/features/announcements/domain/entities/announcement.dart';
import 'package:campus_performance/features/announcements/domain/search_announcements.dart';
import 'package:flutter_test/flutter_test.dart';

Announcement item(int id, String title, [String body = '']) => Announcement(
  id: id,
  title: title,
  body: body,
  category: 'Akademik',
  publishedAt: DateTime(2026, 9, 28),
);

void main() {
  final items = [
    item(1, 'Jadwal praktikum Mobile', 'Lab 7.2'),
    item(2, 'Peminjaman laboratorium', 'sampai Jumat'),
    item(3, 'Seminar keamanan', 'Aula'),
  ];

  test('filter mengabaikan huruf besar/kecil', () {
    expect(filterAnnouncements(items, 'LAB').map((a) => a.id), [1, 2]);
  });

  test('query tidak cocok mengembalikan kosong', () {
    expect(filterAnnouncements(items, 'zzz-tak-ada'), isEmpty);
  });

  test('query kosong atau spasi mengembalikan semua', () {
    expect(filterAnnouncements(items, '   '), items);
  });

  test('cocok di isi, bukan hanya judul', () {
    expect(filterAnnouncements(items, 'aula').single.id, 3);
  });
}
