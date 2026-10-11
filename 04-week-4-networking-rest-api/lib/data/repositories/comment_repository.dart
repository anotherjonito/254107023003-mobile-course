import 'package:dio/dio.dart';

import '../models/comment.dart';

class CommentRepository {
  CommentRepository(this._dio);
  final Dio _dio;

  /// Timeout 10 detik sudah diatur terpusat di [createDio], tidak diulang di
  /// sini agar konfigurasi jaringan hanya ada di satu tempat.
  Future<List<Comment>> fetchComments(int postId) async {
    final response = await _dio.get<Object?>(
      '/comments',
      queryParameters: {'postId': postId},
    );
    final data = response.data;
    if (data is! List) {
      throw const FormatException('Respons komentar bukan array JSON');
    }
    return data
        .whereType<Map<String, dynamic>>()
        .map(Comment.fromJson)
        .toList();
  }
}
