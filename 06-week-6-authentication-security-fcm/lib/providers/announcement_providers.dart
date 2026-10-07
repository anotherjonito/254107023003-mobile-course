import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/announcement_repository.dart';
import '../messaging/push_service.dart';
import '../models/announcement.dart';
import 'auth_provider.dart';

final announcementRepositoryProvider = Provider<AnnouncementRepository>(
  (ref) => AnnouncementRepository(ref.watch(dioProvider)),
);

final announcementsProvider = FutureProvider.autoDispose<List<Announcement>>(
  (ref) => ref.watch(announcementRepositoryProvider).fetchAnnouncements(),
  retry: (retryCount, error) => null,
);

final announcementProvider = FutureProvider.autoDispose
    .family<Announcement, int>(
      (ref, id) =>
          ref.watch(announcementRepositoryProvider).fetchAnnouncement(id),
      retry: (retryCount, error) => null,
    );

/// Diisi di `main()` karena PushService butuh callback ke router.
final pushServiceProvider = Provider<PushService>(
  (ref) => throw UnimplementedError('pushServiceProvider harus di-override'),
);
