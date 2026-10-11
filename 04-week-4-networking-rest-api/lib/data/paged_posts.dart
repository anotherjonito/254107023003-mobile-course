import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'models/post.dart';
import 'providers.dart';

class PagedPostsState {
  const PagedPostsState({
    this.items = const [],
    this.page = 0,
    this.isLoadingFirst = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
  });

  final List<Post> items;
  final int page;
  final bool isLoadingFirst;
  final bool isLoadingMore;
  final bool hasMore;
  final Object? error;
}

class PagedPostsNotifier extends Notifier<PagedPostsState> {
  static const pageSize = 10;

  @override
  PagedPostsState build() {
    Future.microtask(loadFirstPage);
    return const PagedPostsState(isLoadingFirst: true);
  }

  Future<void> loadFirstPage() async {
    state = const PagedPostsState(isLoadingFirst: true);
    try {
      final items = await ref
          .read(postRepositoryProvider)
          .fetchPostsPage(page: 1, limit: pageSize);
      state = PagedPostsState(
        items: items,
        page: 1,
        hasMore: items.length == pageSize,
      );
    } catch (e) {
      state = PagedPostsState(error: e);
    }
  }

  Future<void> loadNextPage() async {
    // Guard: cegah request ganda saat listener scroll terpanggil berkali-kali,
    // dan berhenti bila data habis atau halaman pertama belum siap.
    if (state.isLoadingFirst || state.isLoadingMore || !state.hasMore) return;
    final currentItems = state.items;
    final currentPage = state.page;
    state = PagedPostsState(
      items: currentItems,
      page: currentPage,
      isLoadingMore: true,
    );
    try {
      final next = currentPage + 1;
      final items = await ref
          .read(postRepositoryProvider)
          .fetchPostsPage(page: next, limit: pageSize);
      state = PagedPostsState(
        items: [...currentItems, ...items],
        page: next,
        hasMore: items.length == pageSize,
      );
    } catch (e) {
      // Data lama dipertahankan; footer menampilkan tombol coba lagi.
      state = PagedPostsState(items: currentItems, page: currentPage, error: e);
    }
  }
}

final pagedPostsProvider =
    NotifierProvider<PagedPostsNotifier, PagedPostsState>(
      PagedPostsNotifier.new,
    );
