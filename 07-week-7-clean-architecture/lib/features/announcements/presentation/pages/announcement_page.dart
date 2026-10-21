import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/failures.dart';
import '../../../../core/format.dart';
import '../providers/announcement_providers.dart';

class AnnouncementPage extends ConsumerWidget {
  const AnnouncementPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(announcementProvider(id));
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Pengumuman #$id')),
      body: detail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(messageOf(err))),
        data: (item) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Chip(label: Text(item.category)),
            const SizedBox(height: 8),
            Text(item.title, style: textTheme.headlineSmall),
            if (item.publishedAt != null)
              Text(
                'Diterbitkan ${formatDateTime(item.publishedAt!)}',
                style: textTheme.labelMedium,
              ),
            const Divider(height: 24),
            Text(item.body, style: textTheme.bodyLarge),
          ],
        ),
      ),
    );
  }
}
