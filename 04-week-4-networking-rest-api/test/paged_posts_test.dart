import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:week4_api/data/paged_posts.dart';
import 'package:week4_api/data/providers.dart';

import 'support/fakes.dart';

Future<ProviderContainer> loadedContainer(FakePostRepository repo) async {
  final container = ProviderContainer.test(
    overrides: [postRepositoryProvider.overrideWithValue(repo)],
  );
  container.read(pagedPostsProvider);
  await container.read(pagedPostsProvider.notifier).loadFirstPage();
  return container;
}

void main() {
  test(
    'halaman pertama berisi 10 item dan masih ada halaman berikut',
    () async {
      final container = await loadedContainer(
        FakePostRepository(totalItems: 25),
      );

      final state = container.read(pagedPostsProvider);
      expect(state.items.length, 10);
      expect(state.page, 1);
      expect(state.hasMore, isTrue);
    },
  );

  test('loadNextPage menambah data tanpa menghapus data lama', () async {
    final container = await loadedContainer(FakePostRepository(totalItems: 25));
    final notifier = container.read(pagedPostsProvider.notifier);

    await notifier.loadNextPage();
    await notifier.loadNextPage();

    final state = container.read(pagedPostsProvider);
    expect(state.items.map((p) => p.id), List.generate(25, (i) => i + 1));
    expect(state.hasMore, isFalse);
  });

  test('guard: dua panggilan bersamaan hanya memicu satu request', () async {
    final repo = FakePostRepository(totalItems: 30);
    final container = await loadedContainer(repo);
    final notifier = container.read(pagedPostsProvider.notifier);

    repo.gate = Completer<void>();
    final first = notifier.loadNextPage();
    final second = notifier.loadNextPage();
    repo.gate!.complete();
    await Future.wait([first, second]);

    expect(repo.requestedPages.where((page) => page == 2).length, 1);
    expect(container.read(pagedPostsProvider).items.length, 20);
  });

  test('data habis: loadNextPage tidak memanggil server lagi', () async {
    final repo = FakePostRepository(totalItems: 10);
    final container = await loadedContainer(repo);
    final notifier = container.read(pagedPostsProvider.notifier);

    await notifier.loadNextPage(); // halaman 2 kosong -> hasMore false
    final requests = repo.requestedPages.length;
    await notifier.loadNextPage();

    expect(repo.requestedPages.length, requests);
    expect(container.read(pagedPostsProvider).hasMore, isFalse);
  });

  test('error di halaman pertama tersimpan di state', () async {
    final container = await loadedContainer(
      FakePostRepository(throwError: true),
    );

    final state = container.read(pagedPostsProvider);
    expect(state.items, isEmpty);
    expect(state.error, isNotNull);
  });
}
