import 'package:dio/dio.dart';

import '../models/post.dart';

class PostRepository {
  PostRepository(this._dio);
  final Dio _dio;

  Future<List<Post>> fetchPosts() async {
    final response = await _dio.get<Object?>('/posts');
    return _parseList(response.data);
  }

  Future<List<Post>> fetchPostsPage({required int page, int limit = 10}) async {
    final response = await _dio.get<Object?>(
      '/posts',
      queryParameters: {'_page': page, '_limit': limit},
    );
    return _parseList(response.data);
  }

  Future<Post> fetchPost(int id) async {
    final response = await _dio.get<Object?>('/posts/$id');
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const FormatException('Respons detail post bukan objek JSON');
    }
    return Post.fromJson(data);
  }

  List<Post> _parseList(Object? data) {
    if (data is! List) {
      throw const FormatException('Respons daftar post bukan array JSON');
    }
    return data.whereType<Map<String, dynamic>>().map(Post.fromJson).toList();
  }
}
