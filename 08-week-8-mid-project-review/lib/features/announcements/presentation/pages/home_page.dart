import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/failures.dart';
import '../../../../core/routes.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../providers/announcement_providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  Future<void> _logout(WidgetRef ref) async {
    try {
      await ref.read(pushServiceProvider).disable();
    } catch (_) {
      // Pencabutan token gagal tidak boleh menghalangi logout.
    }
    await ref.read(authStateProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcements = ref.watch(announcementsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengumuman kampus'),
        actions: [
          IconButton(
            tooltip: 'Notifikasi & sesi',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(Routes.notifications),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(ref),
          ),
        ],
      ),
      body: announcements.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(messageOf(err)),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => ref.invalidate(announcementsProvider),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
        data: (items) => items.isEmpty
            ? const Center(child: Text('Belum ada pengumuman.'))
            : RefreshIndicator(
                onRefresh: () => ref.refresh(announcementsProvider.future),
                child: ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${item.id}')),
                      title: Text(item.title),
                      subtitle: Text(item.category),
                      onTap: () => context.push(Routes.announcement(item.id)),
                    );
                  },
                ),
              ),
      ),
    );
  }
}
