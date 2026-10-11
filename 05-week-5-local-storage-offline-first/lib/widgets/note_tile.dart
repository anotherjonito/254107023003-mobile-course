import 'package:flutter/material.dart';

import '../data/local/note.dart';
import '../format.dart';

class NoteTile extends StatelessWidget {
  const NoteTile({required this.note, this.onTap, super.key});

  final Note note;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      title: Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${shortDateTime(note.updatedAt)} · '
        '${note.body.isEmpty ? '(tanpa isi)' : note.body}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: note.dirty
          ? Chip(
              avatar: Icon(Icons.cloud_upload_outlined, color: scheme.error),
              label: const Text('Belum tersinkron'),
              visualDensity: VisualDensity.compact,
            )
          : Tooltip(
              message: 'Tersinkron',
              child: Icon(Icons.cloud_done_outlined, color: scheme.primary),
            ),
      onTap: onTap,
    );
  }
}
