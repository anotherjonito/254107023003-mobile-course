import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/network_errors.dart';
import '../data/paged_posts.dart';
import '../routes.dart';
import '../widgets/error_view.dart';
import '../widgets/post_tile.dart';

class PagedPostPage extends ConsumerStatefulWidget {
  const PagedPostPage({super.key});

  @override
  ConsumerState<PagedPostPage> createState() => _PagedPostPageState();
}

class _PagedPostPageState extends ConsumerState<PagedPostPage> {
  static const _prefetchDistance = 200.0;
  final _controller = ScrollController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_maybeLoadMore);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _maybeLoadMore() {
    if (!_controller.hasClients) return;
    final position = _controller.position;
    if (position.pixels >= position.maxScrollExtent - _prefetchDistance) {
      ref.read(pagedPostsProvider.notifier).loadNextPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(pagedPostsProvider);
    final notifier = ref.read(pagedPostsProvider.notifier);

    // Jika 10 item pertama belum memenuhi layar (layar tinggi/tablet, atau
    // tile satu baris), list tidak bisa di-scroll sehingga listener tidak
    // pernah terpanggil. Cek ulang setelah frame dirender.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && state.error == null) _maybeLoadMore();
    });

    final Widget body;
    if (state.isLoadingFirst) {
      body = const Center(child: CircularProgressIndicator());
    } else if (state.error != null && state.items.isEmpty) {
      body = ErrorView(
        message: friendlyErrorMessage(state.error!),
        onRetry: notifier.loadFirstPage,
      );
    } else if (state.items.isEmpty) {
      body = const Center(child: Text('Belum ada data dari server.'));
    } else {
      body = RefreshIndicator(
        onRefresh: notifier.loadFirstPage,
        child: ListView.builder(
          controller: _controller,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: state.items.length + 1,
          itemBuilder: (context, index) {
            if (index == state.items.length) {
              return _ListFooter(state: state, onRetry: notifier.loadNextPage);
            }
            final post = state.items[index];
            return PostTile(
              post: post,
              onTap: () => context.push(Routes.postDetail(post.id)),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Posts Paged (${state.items.length})'),
        actions: [
          IconButton(
            tooltip: 'Daftar tanpa pagination',
            icon: const Icon(Icons.view_list),
            onPressed: () => context.push(Routes.allPosts),
          ),
        ],
      ),
      body: body,
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state, required this.onRetry});

  final PagedPostsState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final Widget child;
    if (state.error != null) {
      child = Column(
        children: [
          Text(friendlyErrorMessage(state.error!), textAlign: TextAlign.center),
          TextButton(
            onPressed: onRetry,
            child: const Text('Coba muat halaman berikutnya'),
          ),
        ],
      );
    } else if (!state.hasMore) {
      child = const Text('Semua data termuat.');
    } else {
      child = const CircularProgressIndicator();
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(child: child),
    );
  }
}
