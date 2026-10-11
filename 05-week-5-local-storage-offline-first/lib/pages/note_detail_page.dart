import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/providers.dart';
import '../format.dart';
import '../routes.dart';
import 'notes_page.dart';

class NoteDetailPage extends ConsumerWidget {
  const NoteDetailPage({required this.id, super.key});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noteAsync = ref.watch(noteByIdProvider(id));
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Catatan #$id')),
      body: noteAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            const Center(child: Text('Gagal membaca catatan dari database.')),
        data: (note) {
          if (note == null) {
            return Center(child: Text('Catatan #$id tidak ditemukan.'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(note.title, style: textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Diubah ${shortDateTime(note.updatedAt)} · '
                '${note.dirty ? 'belum tersinkron' : 'tersinkron'}',
                style: textTheme.labelMedium,
              ),
              const Divider(height: 24),
              Text(note.body.isEmpty ? '(tanpa isi)' : note.body),
              const SizedBox(height: 24),
              Row(
                children: [
                  FilledButton.icon(
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                    onPressed: () async {
                      final result = await showDialog<(String, String)>(
                        context: context,
                        builder: (_) => NoteFormDialog(
                          initialTitle: note.title,
                          initialBody: note.body,
                        ),
                      );
                      if (result == null) return;
                      await ref
                          .read(noteRepositoryProvider)
                          .updateNote(id, title: result.$1, body: result.$2);
                      ref
                        ..invalidate(noteByIdProvider(id))
                        ..invalidate(notesProvider);
                    },
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Hapus'),
                    onPressed: () async {
                      await ref.read(notesProvider.notifier).remove(id);
                      if (context.mounted) context.go(Routes.home);
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
