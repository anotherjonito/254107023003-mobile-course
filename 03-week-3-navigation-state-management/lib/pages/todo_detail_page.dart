import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/todo_provider.dart';

class TodoDetailPage extends ConsumerWidget {
  const TodoDetailPage({required this.id, super.key});

  final int? id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todo = id == null ? null : ref.watch(todoByIdProvider(id!));
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text('Detail tugas ${id ?? '-'}')),
      body: todo == null
          ? Center(child: Text('Tugas dengan id ${id ?? '-'} tidak ditemukan'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(todo.title, style: textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text('Anda membuka item dengan id: ${todo.id}'),
                Text(
                  'Dibuat: ${todo.createdAt.toLocal().toString().substring(0, 16)}',
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Sudah selesai'),
                  value: todo.done,
                  onChanged: (_) =>
                      ref.read(todoListProvider.notifier).toggle(todo.id),
                ),
              ],
            ),
    );
  }
}
