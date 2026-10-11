import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week4_api/data/models/post.dart';
import 'package:week4_api/data/network_errors.dart';
import 'package:week4_api/data/providers.dart';

import 'support/fakes.dart';

void main() {
  test('fromJson aman terhadap field yang hilang', () {
    final post = Post.fromJson({'id': 7});
    expect(post.id, 7);
    expect(post.title, '');
    expect(post.userId, 0);
  });

  test('fromJson menerima angka berbentuk string dan tipe salah', () {
    final post = Post.fromJson({
      'id': '12',
      'userId': 3.0,
      'title': null,
      'body': 42,
    });
    expect(post.id, 12);
    expect(post.userId, 3);
    expect(post.title, '');
    expect(post.body, '42');
  });

  test('friendlyErrorMessage untuk connection error', () {
    final err = DioException(
      requestOptions: RequestOptions(path: '/posts'),
      type: DioExceptionType.connectionError,
    );
    expect(friendlyErrorMessage(err), contains('terhubung'));
  });

  test('friendlyErrorMessage memetakan timeout, 401, 404, 500', () {
    expect(
      friendlyErrorMessage(dioError(DioExceptionType.receiveTimeout)),
      contains('timeout'),
    );
    expect(
      friendlyErrorMessage(dioError(DioExceptionType.badResponse, status: 401)),
      contains('Akses ditolak (401)'),
    );
    expect(
      friendlyErrorMessage(dioError(DioExceptionType.badResponse, status: 404)),
      'Data tidak ditemukan (404).',
    );
    expect(
      friendlyErrorMessage(dioError(DioExceptionType.badResponse, status: 500)),
      contains('Server bermasalah (500)'),
    );
    expect(
      friendlyErrorMessage(const FormatException('x')),
      contains('Format data'),
    );
  });

  test('provider sukses dengan repository palsu', () async {
    final container = ProviderContainer(
      overrides: [
        postRepositoryProvider.overrideWithValue(
          FakePostRepository(
            items: [const Post(userId: 1, id: 1, title: 'Tes', body: 'Isi')],
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final posts = await readPostsOnce(container);
    expect(posts.length, 1);
    expect(posts.first.title, 'Tes');
  });

  test('provider error dengan repository palsu', () async {
    final container = ProviderContainer(
      overrides: [
        postRepositoryProvider.overrideWithValue(
          FakePostRepository(throwError: true),
        ),
      ],
    );
    addTearDown(container.dispose);
    final err = await readPostsErrorOnce(container);
    expect(err, isA<DioException>());
    expect(friendlyErrorMessage(err!), contains('terhubung'));
  });
}
