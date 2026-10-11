import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/comment.dart';
import '../data/models/post.dart';
import '../data/network_errors.dart';
import '../data/providers.dart';
import '../widgets/error_view.dart';

class PostDetailPage extends ConsumerWidget {
  const PostDetailPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postAsync = ref.watch(postDetailProvider(id));

    return Scaffold(
      appBar: AppBar(title: Text('Post #$id')),
      body: postAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => ErrorView(
          message: friendlyErrorMessage(err),
          onRetry: () => ref.invalidate(postDetailProvider(id)),
        ),
        data: (post) => _PostDetail(post: post),
      ),
    );
  }
}

class _PostDetail extends ConsumerWidget {
  const _PostDetail({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final commentsAsync = ref.watch(commentsProvider(post.id));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(post.title, style: textTheme.titleLarge),
        const SizedBox(height: 4),
        Text('User #${post.userId}', style: textTheme.labelMedium),
        const SizedBox(height: 12),
        Text(post.body, style: textTheme.bodyLarge),
        const Divider(height: 32),
        Text('Komentar', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        ...commentsAsync.when(
          loading: () => const [
            Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
          error: (err, _) => [
            Text(friendlyErrorMessage(err)),
            TextButton(
              onPressed: () => ref.invalidate(commentsProvider(post.id)),
              child: const Text('Coba lagi'),
            ),
          ],
          data: (comments) => comments.isEmpty
              ? const [Text('Belum ada komentar.')]
              : [for (final comment in comments) _CommentTile(comment)],
        ),
      ],
    );
  }
}

class _CommentTile extends StatelessWidget {
  const _CommentTile(this.comment);

  final Comment comment;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.mode_comment_outlined),
      title: Text(comment.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${comment.email}\n${comment.body}'),
      isThreeLine: true,
    );
  }
}
