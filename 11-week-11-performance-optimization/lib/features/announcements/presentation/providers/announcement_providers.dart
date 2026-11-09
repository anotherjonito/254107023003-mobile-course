import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/providers.dart';
import '../../data/repositories/announcement_repository_impl.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';
import '../../domain/usecases/get_announcements.dart';

// Data layer: implementasi disuntikkan, mudah diganti fake saat test.
final announcementRepositoryProvider = Provider<AnnouncementRepository>(
  (ref) => AnnouncementRepositoryImpl(ref.watch(dioProvider)),
);

// Domain layer: use case menerima abstraksi.
final getAnnouncementsProvider = Provider<GetAnnouncements>(
  (ref) => GetAnnouncements(ref.watch(announcementRepositoryProvider)),
);

// Presentation layer: state untuk UI. Failure dilempar apa adanya sehingga
// UI cukup memanggil `messageOf(error)`.
final announcementsProvider = FutureProvider.autoDispose<List<Announcement>>((
  ref,
) async {
  final result = await ref.watch(getAnnouncementsProvider).call();
  if (result.failure != null) throw result.failure!;
  return result.items;
}, retry: (retryCount, error) => null);

/// Detail: satu baris ke repository, tanpa use case (tidak ada aturan bisnis).
final announcementProvider = FutureProvider.autoDispose
    .family<Announcement, int>((ref, id) async {
      final result = await ref
          .watch(announcementRepositoryProvider)
          .fetchById(id);
      if (result.failure != null) throw result.failure!;
      return result.item!;
    }, retry: (retryCount, error) => null);
