import 'package:campus_architecture/core/failures.dart';
import 'package:campus_architecture/features/announcements/domain/entities/announcement.dart';
import 'package:campus_architecture/features/announcements/domain/repositories/announcement_repository.dart';
import 'package:campus_architecture/features/announcements/domain/usecases/get_announcements.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAnnouncementRepository implements AnnouncementRepository {
  FakeAnnouncementRepository({this.items = const [], this.fail = false});

  final List<Announcement> items;
  final bool fail;

  @override
  Future<({List<Announcement> items, Failure? failure})> fetchAll() async {
    if (fail) {
      return (
        items: const <Announcement>[],
        failure: const NetworkFailure('offline (simulasi)'),
      );
    }
    return (items: items, failure: null);
  }

  @override
  Future<({Announcement? item, Failure? failure})> fetchById(int id) =>
      throw UnimplementedError();
}

Announcement announcement(int id, String title) => Announcement(
  id: id,
  title: title,
  body: '',
  category: 'Akademik',
  publishedAt: DateTime(2026, 9, 27),
);

void main() {
  test('GetAnnouncements meneruskan daftar dari repository', () async {
    final repo = FakeAnnouncementRepository(items: [announcement(1, 'A')]);

    final result = await GetAnnouncements(repo).call();

    expect(result.failure, isNull);
    expect(result.items.length, 1);
    expect(result.items.first.title, 'A');
  });

  test('GetAnnouncements meneruskan failure tanpa melempar', () async {
    final repo = FakeAnnouncementRepository(fail: true);

    final result = await GetAnnouncements(repo).call();

    expect(result.failure, isA<NetworkFailure>());
    expect(result.items, isEmpty);
  });

  test('GetAnnouncements membuang item yang tidak bisa dibuka', () async {
    final repo = FakeAnnouncementRepository(
      items: [
        announcement(1, 'Valid'),
        announcement(0, 'Tanpa id'),
        announcement(2, '   '),
      ],
    );

    final result = await GetAnnouncements(repo).call();

    expect(result.items.map((a) => a.title), ['Valid']);
  });
}
