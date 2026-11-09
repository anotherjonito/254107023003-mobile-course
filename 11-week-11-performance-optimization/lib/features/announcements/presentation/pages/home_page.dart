import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/failures.dart';
import '../../../../core/routes.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../../domain/announcement_index.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/query_from_scan.dart';
import '../providers/announcement_providers.dart';
import '../providers/scanner_provider.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _query = '';
  List<Announcement>? _source;
  AnnouncementIndex? _index;

  AnnouncementIndex _indexFor(List<Announcement> items) {
    if (!identical(_source, items)) {
      _source = items;
      _index = AnnouncementIndex(items);
    }
    return _index!;
  }

  bool _scanning = false;
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final started = _search.text;
    setState(() => _scanning = true);
    try {
      final recognized = await ref.read(textScannerProvider).recognize();
      if (!mounted) return;
      final next = queryFromRecognizedText(
        currentQuery: _search.text,
        queryWhenScanStarted: started,
        recognized: recognized,
      );
      _search.value = TextEditingValue(
        text: next,
        selection: TextSelection.collapsed(offset: next.length),
      );
      setState(() => _query = next);
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _logout(WidgetRef ref) async {
    try {
      await ref.read(pushServiceProvider).disable();
    } catch (_) {
      // Pencabutan token gagal tidak boleh menghalangi logout.
    }
    await ref.read(authStateProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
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
        data: (items) {
          final visible = _indexFor(items).find(_query);
          if (items.isEmpty) {
            return const Center(child: Text('Belum ada pengumuman.'));
          }
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  key: const Key('search-field'),
                  controller: _search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Cari judul atau isi',
                    suffixIcon: IconButton(
                      tooltip: 'Pindai papan',
                      onPressed: _scanning ? null : _scan,
                      icon: _scanning
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.document_scanner_outlined),
                    ),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: visible.isEmpty
                    ? Center(child: Text('Tidak ada hasil untuk "$_query".'))
                    : RefreshIndicator(
                        onRefresh: () =>
                            ref.refresh(announcementsProvider.future),
                        child: ListView.separated(
                          itemCount: visible.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final item = visible[index];
                            return ListTile(
                              leading: CircleAvatar(child: Text('${item.id}')),
                              title: Text(item.title),
                              subtitle: Text(item.category),
                              onTap: () =>
                                  context.push(Routes.announcement(item.id)),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
