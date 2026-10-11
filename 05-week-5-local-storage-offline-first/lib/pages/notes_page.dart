import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/local/note.dart';
import '../data/providers.dart';
import '../data/sync.dart';
import '../routes.dart';
import '../widgets/note_tile.dart';

String syncErrorMessage(Object error) => switch (error) {
  OfflineException() => 'Mode offline: perubahan tetap tersimpan di perangkat.',
  DioException() => 'Tidak ada koneksi. Catatan tetap aman di perangkat.',
  _ => 'Sinkronisasi gagal. Coba lagi nanti.',
};

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesProvider);
    final syncing = ref.watch(syncProvider).isLoading;
    final offline = ref.watch(forceOfflineProvider);
    final dirtyCount =
        notesAsync.value?.where((note) => note.dirty).length ?? 0;

    ref.listen(syncProvider, (previous, next) {
      if (previous?.isLoading != true || next.isLoading) return;
      final messenger = ScaffoldMessenger.of(context);
      next.whenOrNull(
        data: (result) {
          if (result == null) return;
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                '${result.sent} catatan tersinkron, '
                '${result.stillDirty} masih menunggu.',
              ),
            ),
          );
        },
        error: (error, _) => messenger.showSnackBar(
          SnackBar(content: Text(syncErrorMessage(error))),
        ),
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Notes'),
        actions: [
          IconButton(
            tooltip: 'Sinkronkan ($dirtyCount belum tersinkron)',
            onPressed: syncing
                ? null
                : () => ref.read(syncProvider.notifier).sync(),
            icon: syncing
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Badge(
                    // Angka badge sudah ada di tooltip; tanpa ExcludeSemantics
                    // screen reader hanya membacakan "3" untuk tombol ini.
                    label: ExcludeSemantics(child: Text('$dirtyCount')),
                    isLabelVisible: dirtyCount > 0,
                    child: const Icon(Icons.sync),
                  ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (offline)
            const MaterialBanner(
              content: Text('Simulasi offline aktif (lihat Pengaturan).'),
              leading: Icon(Icons.cloud_off),
              actions: [SizedBox.shrink()],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Icon(
                  dirtyCount == 0 ? Icons.cloud_done : Icons.cloud_queue,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  dirtyCount == 0
                      ? 'Semua catatan tersinkron'
                      : '$dirtyCount catatan belum tersinkron',
                ),
              ],
            ),
          ),
          Expanded(
            child: notesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Gagal membaca database lokal.'),
                    TextButton(
                      onPressed: () => ref.invalidate(notesProvider),
                      child: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
              data: (notes) => notes.isEmpty
                  ? const Center(child: Text('Belum ada catatan.'))
                  : _NotesList(notes: notes),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah catatan',
        onPressed: () => _addNote(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _addNote(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (context) => const NoteFormDialog(),
    );
    if (result == null) return;
    await ref.read(notesProvider.notifier).add(result.$1, result.$2);
  }
}

class _NotesList extends StatelessWidget {
  const _NotesList({required this.notes});

  final List<Note> notes;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: notes.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final note = notes[index];
        return NoteTile(
          key: ValueKey(note.id),
          note: note,
          onTap: () => context.go(Routes.noteDetail(note.id!)),
        );
      },
    );
  }
}

class NoteFormDialog extends StatefulWidget {
  const NoteFormDialog({
    this.initialTitle = '',
    this.initialBody = '',
    super.key,
  });

  final String initialTitle;
  final String initialBody;

  @override
  State<NoteFormDialog> createState() => _NoteFormDialogState();
}

class _NoteFormDialogState extends State<NoteFormDialog> {
  late final _title = TextEditingController(text: widget.initialTitle);
  late final _body = TextEditingController(text: widget.initialBody);
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Judul wajib diisi');
      return;
    }
    Navigator.pop(context, (title, _body.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Catatan'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            decoration: InputDecoration(labelText: 'Judul', errorText: _error),
          ),
          TextField(
            controller: _body,
            decoration: const InputDecoration(labelText: 'Isi'),
            minLines: 1,
            maxLines: 4,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Simpan')),
      ],
    );
  }
}
