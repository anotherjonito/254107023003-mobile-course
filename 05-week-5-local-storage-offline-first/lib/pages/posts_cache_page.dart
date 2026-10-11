import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../format.dart';

class PostsCachePage extends ConsumerWidget {
  const PostsCachePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(cachedPostsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts (cache-first)'),
        actions: [
          IconButton(
            tooltip: 'Segarkan dari jaringan',
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(cachedPostsProvider.notifier).refresh(),
          ),
        ],
      ),
      body: postsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            const Center(child: Text('Cache lokal tidak dapat dibaca.')),
        data: (state) {
          final snapshot = state.snapshot;
          final status = state.refreshing
              ? 'Menyegarkan di background…'
              : state.lastError != null
              ? 'Offline — menampilkan cache '
                    '${snapshot.cachedAt == null ? '(kosong)' : shortDateTime(snapshot.cachedAt!)}'
              : 'Diperbarui ${snapshot.cachedAt == null ? '-' : shortDateTime(snapshot.cachedAt!)}';
          return Column(
            children: [
              if (state.refreshing) const LinearProgressIndicator(),
              ListTile(
                dense: true,
                leading: Icon(
                  state.lastError != null ? Icons.cloud_off : Icons.storage,
                ),
                title: Text(status),
                subtitle: Text('${snapshot.posts.length} post di cache SQLite'),
              ),
              const Divider(height: 1),
              Expanded(
                child: snapshot.posts.isEmpty
                    ? const Center(
                        child: Text(
                          'Cache masih kosong. Buka halaman ini saat online.',
                        ),
                      )
                    : ListView.builder(
                        itemCount: snapshot.posts.length,
                        itemBuilder: (context, index) {
                          final post = snapshot.posts[index];
                          return ListTile(
                            leading: CircleAvatar(child: Text('${post.id}')),
                            title: Text(
                              post.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
