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

class EmptyRepository implements AnnouncementRepository {
  @override
  Future<({List<Announcement> items, Failure? failure})> fetchAll() async =>
      (items: const <Announcement>[], failure: null);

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
  testWidgets('daftar kosong menampilkan pesan, bukan layar blank', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          announcementRepositoryProvider.overrideWithValue(EmptyRepository()),
          pushServiceProvider.overrideWithValue(
            PushService(onRoute: (_) {}, devices: NoopDevices.new),
          ),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada pengumuman.'), findsOneWidget);
  });
}
