import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/todo.dart';

class TodoListNotifier extends Notifier<List<Todo>> {
  int _nextId = 1;

  @override
  List<Todo> build() => const [];

  /// Mengembalikan `false` jika judul kosong sehingga tidak ada yang ditambah.
  bool add(String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return false;
    state = [
      ...state,
      Todo(id: _nextId++, title: trimmed, createdAt: DateTime.now()),
    ];
    return true;
  }

  void toggle(int id) {
    state = [
      for (final todo in state)
        if (todo.id == id) todo.copyWith(done: !todo.done) else todo,
    ];
  }

  void remove(int id) {
    state = [
      for (final todo in state)
        if (todo.id != id) todo,
    ];
  }
}

final todoListProvider = NotifierProvider<TodoListNotifier, List<Todo>>(
  TodoListNotifier.new,
);

class TodoFilterNotifier extends Notifier<TodoFilter> {
  @override
  TodoFilter build() => TodoFilter.all;

  void select(TodoFilter filter) => state = filter;
}

final todoFilterProvider = NotifierProvider<TodoFilterNotifier, TodoFilter>(
  TodoFilterNotifier.new,
);

/// Provider turunan: daftar yang ditampilkan sesuai filter aktif.
final filteredTodosProvider = Provider<List<Todo>>((ref) {
  final todos = ref.watch(todoListProvider);
  return switch (ref.watch(todoFilterProvider)) {
    TodoFilter.all => todos,
    TodoFilter.active => [
      for (final todo in todos)
        if (!todo.done) todo,
    ],
    TodoFilter.done => [
      for (final todo in todos)
        if (todo.done) todo,
    ],
  };
});

final todoByIdProvider = Provider.family<Todo?, int>((ref, id) {
  for (final todo in ref.watch(todoListProvider)) {
    if (todo.id == id) return todo;
  }
  return null;
});
