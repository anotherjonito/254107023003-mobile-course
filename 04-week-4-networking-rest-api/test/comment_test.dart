import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week4_api/data/models/comment.dart';
import 'package:week4_api/data/providers.dart';

import 'support/fakes.dart';

void main() {
  test('Comment.fromJson aman bila semua field hilang', () {
    final comment = Comment.fromJson(const {});
    expect(comment.id, 0);
    expect(comment.postId, 0);
    expect(comment.name, '');
    expect(comment.email, '');
    expect(comment.body, '');
  });

  test('Comment.fromJson: postId string dan email null tidak crash', () {
    final comment = Comment.fromJson({
      'postId': '4',
      'id': 21,
      'name': 'nama',
      'email': null,
      'body': 'isi',
    });
    expect(comment.postId, 4);
    expect(comment.email, '');
  });

  test(
    'commentsProvider: daftar kosong menjadi data kosong, bukan error',
    () async {
      final container = ProviderContainer.test(
        overrides: [
          commentRepositoryProvider.overrideWithValue(FakeCommentRepository()),
        ],
      );
      final sub = container.listen(commentsProvider(1), (_, _) {});
      addTearDown(sub.close);

      expect(await container.read(commentsProvider(1).future), isEmpty);
    },
  );

  test('postDetailProvider memakai data list yang sudah dimuat', () async {
    final repo = FakePostRepository(totalItems: 10);
    final container = ProviderContainer.test(
      overrides: [postRepositoryProvider.overrideWithValue(repo)],
    );
    final sub = container.listen(postDetailProvider(3), (_, _) {});
    addTearDown(sub.close);

    final post = await container.read(postDetailProvider(3).future);
    expect(post.title, 'Judul 3');
  });
}
