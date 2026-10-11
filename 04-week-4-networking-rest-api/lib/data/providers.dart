import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_client.dart';
import 'models/comment.dart';
import 'models/post.dart';
import 'paged_posts.dart';
import 'repositories/comment_repository.dart';
import 'repositories/post_repository.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = createDio();
  ref.onDispose(dio.close);
  return dio;
});

final postRepositoryProvider = Provider<PostRepository>(
  (ref) => PostRepository(ref.watch(dioProvider)),
);

final commentRepositoryProvider = Provider<CommentRepository>(
  (ref) => CommentRepository(ref.watch(dioProvider)),
);

class PostListNotifier extends AsyncNotifier<List<Post>> {
  @override
  Future<List<Post>> build() async {
    // Exception dari repository otomatis menjadi AsyncError.
    final repository = ref.watch(postRepositoryProvider);
    return repository.fetchPosts();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(postRepositoryProvider);
      state = AsyncData(await repository.fetchPosts());
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final postListProvider = AsyncNotifierProvider<PostListNotifier, List<Post>>(
  PostListNotifier.new,
  // Retry otomatis Riverpod 3 dimatikan agar error langsung tampil di UI
  // dan test tidak menggantung menunggu retry.
  retry: (retryCount, error) => null,
);

/// Detail post: pakai data yang sudah dimuat bila ada, jika halaman dibuka
/// langsung (deep link) ambil dari repository.
final postDetailProvider = FutureProvider.autoDispose.family<Post, int>((
  ref,
  id,
) async {
  // `.exists` dicek dulu agar membaca provider list tidak memicu request baru.
  final loaded = <Post>[
    if (ref.read(pagedPostsProvider.exists))
      ...ref.read(pagedPostsProvider).items,
    if (ref.read(postListProvider.exists)) ...?ref.read(postListProvider).value,
  ];
  for (final post in loaded) {
    if (post.id == id) return post;
  }
  return ref.read(postRepositoryProvider).fetchPost(id);
}, retry: (retryCount, error) => null);

class CommentsNotifier extends AsyncNotifier<List<Comment>> {
  CommentsNotifier(this.postId);
  final int postId;

  @override
  Future<List<Comment>> build() =>
      ref.watch(commentRepositoryProvider).fetchComments(postId);
}

final commentsProvider = AsyncNotifierProvider.autoDispose
    .family<CommentsNotifier, List<Comment>, int>(
      CommentsNotifier.new,
      retry: (retryCount, error) => null,
    );
