import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week3_navigation/models/todo.dart';
import 'package:week3_navigation/providers/todo_provider.dart';

void main() {
  late ProviderContainer container;

  setUp(() => container = ProviderContainer.test());

  TodoListNotifier notifier() => container.read(todoListProvider.notifier);

  test('add menambah tugas dan memangkas spasi', () {
    expect(notifier().add('  Belajar GoRouter  '), isTrue);

    final todos = container.read(todoListProvider);
    expect(todos.single.title, 'Belajar GoRouter');
    expect(todos.single.done, isFalse);
  });

  test('add menolak judul kosong', () {
    expect(notifier().add('   '), isFalse);
    expect(container.read(todoListProvider), isEmpty);
  });

  test('toggle membuat list baru (immutable), bukan mutasi', () {
    notifier().add('A');
    final before = container.read(todoListProvider);

    notifier().toggle(before.single.id);
    final after = container.read(todoListProvider);

    expect(identical(before, after), isFalse);
    expect(before.single.done, isFalse);
    expect(after.single.done, isTrue);
  });

  test('remove menghapus berdasarkan id', () {
    notifier()
      ..add('A')
      ..add('B');
    final idA = container.read(todoListProvider).first.id;

    notifier().remove(idA);

    expect(container.read(todoListProvider).map((t) => t.title), ['B']);
  });

  test('filteredTodosProvider mengikuti filter aktif', () {
    notifier()
      ..add('A')
      ..add('B');
    notifier().toggle(container.read(todoListProvider).first.id);

    final filter = container.read(todoFilterProvider.notifier);
    filter.select(TodoFilter.active);
    expect(container.read(filteredTodosProvider).map((t) => t.title), ['B']);

    filter.select(TodoFilter.done);
    expect(container.read(filteredTodosProvider).map((t) => t.title), ['A']);
  });

  test('TodoStats menghitung persentase selesai', () {
    final now = DateTime(2026, 9, 1);
    final stats = TodoStats.from([
      Todo(id: 1, title: 'a', createdAt: now, done: true),
      Todo(id: 2, title: 'b', createdAt: now),
      Todo(id: 3, title: 'c', createdAt: now),
    ]);
    expect(stats.total, 3);
    expect(stats.done, 1);
    expect(stats.remaining, 2);
    expect(stats.completionPercent, 33);
    expect(TodoStats.from(const []).completionPercent, 0);
  });
}
