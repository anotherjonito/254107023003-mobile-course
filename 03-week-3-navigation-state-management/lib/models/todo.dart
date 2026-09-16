class Todo {
  const Todo({
    required this.id,
    required this.title,
    required this.createdAt,
    this.done = false,
  });

  final int id;
  final String title;
  final DateTime createdAt;
  final bool done;

  Todo copyWith({String? title, bool? done}) => Todo(
    id: id,
    title: title ?? this.title,
    createdAt: createdAt,
    done: done ?? this.done,
  );
}

enum TodoFilter { all, active, done }

class TodoStats {
  const TodoStats({required this.total, required this.done});

  factory TodoStats.from(List<Todo> todos) =>
      TodoStats(total: todos.length, done: todos.where((t) => t.done).length);

  final int total;
  final int done;

  int get remaining => total - done;

  /// Persentase selesai 0–100, dibulatkan.
  int get completionPercent => total == 0 ? 0 : (done * 100 / total).round();
}
