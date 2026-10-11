import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:week4_api/data/models/comment.dart';
import 'package:week4_api/data/models/post.dart';
import 'package:week4_api/data/providers.dart';
import 'package:week4_api/data/repositories/comment_repository.dart';
import 'package:week4_api/data/repositories/post_repository.dart';

DioException dioError(DioExceptionType type, {int? status}) => DioException(
  requestOptions: RequestOptions(path: '/posts'),
  type: type,
  response: status == null
      ? null
      : Response(
          requestOptions: RequestOptions(path: '/posts'),
          statusCode: status,
        ),
);

Post samplePost(int id) =>
    Post(userId: 1, id: id, title: 'Judul $id', body: 'Isi $id');

class FakePostRepository extends PostRepository {
  FakePostRepository({this.items, this.throwError = false, this.totalItems})
    : super(Dio());

  final List<Post>? items;
  final bool throwError;

  /// Untuk pagination: jumlah total item di "server".
  final int? totalItems;
  final requestedPages = <int>[];
  Completer<void>? gate;

  @override
  Future<List<Post>> fetchPosts() async {
    if (throwError) throw dioError(DioExceptionType.connectionError);
    return items ?? const [];
  }

  @override
  Future<List<Post>> fetchPostsPage({required int page, int limit = 10}) async {
    requestedPages.add(page);
    await gate?.future;
    if (throwError) throw dioError(DioExceptionType.connectionError);
    final total = totalItems ?? 0;
    final start = (page - 1) * limit;
    if (start >= total) return const [];
    final end = start + limit > total ? total : start + limit;
    return [for (var id = start + 1; id <= end; id++) samplePost(id)];
  }

  @override
  Future<Post> fetchPost(int id) async {
    if (throwError) throw dioError(DioExceptionType.badResponse, status: 404);
    return samplePost(id);
  }
}

class FakeCommentRepository extends CommentRepository {
  FakeCommentRepository({this.comments = const []}) : super(Dio());
  final List<Comment> comments;

  @override
  Future<List<Comment>> fetchComments(int postId) async => comments;
}

/// Membaca state pertama yang bukan loading tanpa menunggu retry dan tanpa
/// HTTP sungguhan (pola helper dari codelab, disimpan di folder test).
Future<List<Post>> readPostsOnce(ProviderContainer container) {
  final completer = Completer<List<Post>>();
  final sub = container.listen<AsyncValue<List<Post>>>(postListProvider, (
    previous,
    next,
  ) {
    if (next.isLoading || completer.isCompleted) return;
    if (next.hasError) {
      completer.completeError(next.error!, next.stackTrace);
    } else {
      completer.complete(next.requireValue);
    }
  }, fireImmediately: true);
  return completer.future.whenComplete(sub.close);
}

Future<Object?> readPostsErrorOnce(ProviderContainer container) {
  final completer = Completer<Object?>();
  final sub = container.listen<AsyncValue<List<Post>>>(postListProvider, (
    previous,
    next,
  ) {
    if (next.isLoading || completer.isCompleted) return;
    completer.complete(next.error);
  }, fireImmediately: true);
  return completer.future.whenComplete(sub.close);
}
