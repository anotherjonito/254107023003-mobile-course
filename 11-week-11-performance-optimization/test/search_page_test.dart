import 'package:campus_performance/core/failures.dart';
import 'package:campus_performance/features/announcements/domain/entities/announcement.dart';
import 'package:campus_performance/features/announcements/domain/repositories/announcement_repository.dart';
import 'package:campus_performance/features/announcements/presentation/pages/home_page.dart';
import 'package:campus_performance/features/announcements/presentation/providers/announcement_providers.dart';
import 'package:campus_performance/features/notifications/data/push_service.dart';
import 'package:campus_performance/features/notifications/domain/repositories/device_repository.dart';
import 'package:campus_performance/features/notifications/presentation/providers/notification_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FixedRepository implements AnnouncementRepository {
  @override
  Future<({List<Announcement> items, Failure? failure})> fetchAll() async => (
    items: [
      Announcement(
        id: 1,
        title: 'Jadwal praktikum',
        body: 'Lab',
        category: 'Akademik',
        publishedAt: DateTime(2026, 9, 28),
      ),
    ],
    failure: null,
  );

  @override
  Future<({Announcement? item, Failure? failure})> fetchById(int id) =>
      throw UnimplementedError();
}

class NoopDevices implements DeviceRepository {
  @override
  Future<Failure?> register(String fcmToken) async => null;

  @override
  Future<Failure?> unregister(String fcmToken) async => null;
}

void main() {
  testWidgets('query tidak cocok menampilkan empty state', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          announcementRepositoryProvider.overrideWithValue(FixedRepository()),
          pushServiceProvider.overrideWithValue(
            PushService(onRoute: (_) {}, devices: NoopDevices.new),
          ),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Jadwal praktikum'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('search-field')), 'tidak-ada');
    await tester.pump();

    expect(find.text('Tidak ada hasil untuk "tidak-ada".'), findsOneWidget);
    expect(find.text('Jadwal praktikum'), findsNothing);
  });
}
