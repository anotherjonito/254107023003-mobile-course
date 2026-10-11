import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'local/note.dart';
import 'prefs.dart';
import 'repositories/note_repository.dart';
import 'sync.dart';

// ---------- Preferensi ----------

final prefsRepositoryProvider = Provider((ref) => PrefsRepository());

class DarkModeNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() => ref.watch(prefsRepositoryProvider).getDarkMode();

  Future<void> toggle() async {
    final next = !(state.value ?? false);
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(prefsRepositoryProvider).setDarkMode(next);
      return next;
    });
  }
}

final darkModeProvider = AsyncNotifierProvider<DarkModeNotifier, bool>(
  DarkModeNotifier.new,
);

/// Waktu terakhir dibuka sebelum sesi ini, lalu langsung dicatat ulang.
final lastOpenedProvider = FutureProvider<DateTime?>((ref) async {
  final prefs = ref.watch(prefsRepositoryProvider);
  final previous = await prefs.getLastOpened();
  await prefs.markOpenedNow();
  return previous == null ? null : DateTime.tryParse(previous);
});

/// Simulasi offline deterministik untuk demo dan test.
class ForceOfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final forceOfflineProvider = NotifierProvider<ForceOfflineNotifier, bool>(
  ForceOfflineNotifier.new,
);

// ---------- Catatan ----------

final noteRepositoryProvider = Provider<NoteRepository>(
  (ref) => NoteRepository(),
);

class NotesNotifier extends AsyncNotifier<List<Note>> {
  @override
  Future<List<Note>> build() => ref.watch(noteRepositoryProvider).fetchNotes();

  Future<void> add(String title, String body) async {
    await ref.read(noteRepositoryProvider).addNote(title: title, body: body);
    ref.invalidateSelf();
  }

  Future<void> remove(int id) async {
    await ref.read(noteRepositoryProvider).deleteNote(id);
    ref.invalidateSelf();
  }
}

final notesProvider = AsyncNotifierProvider<NotesNotifier, List<Note>>(
  NotesNotifier.new,
  retry: (retryCount, error) => null,
);

/// Detail selalu dibaca dari repository lokal, bukan dari state list.
final noteByIdProvider = FutureProvider.autoDispose.family<Note?, int>(
  (ref, id) => ref.watch(noteRepositoryProvider).getNote(id),
  retry: (retryCount, error) => null,
);

// ---------- Jaringan & sinkronisasi ----------

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://jsonplaceholder.typicode.com',
      connectTimeout: const Duration(seconds: 8),
      receiveTimeout: const Duration(seconds: 8),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

final notesRemoteProvider = Provider<NotesRemote>(
  (ref) => HttpNotesRemote(ref.watch(dioProvider)),
);

class SyncNotifier extends AsyncNotifier<SyncResult?> {
  // Sinkron (bukan `async`) agar state awal langsung AsyncData(null).
  // Versi async melewati AsyncLoading dulu sehingga listener di NotesPage
  // menganggapnya "sync selesai" dan menampilkan snackbar saat start.
  @override
  FutureOr<SyncResult?> build() => null;

  Future<void> sync() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => syncNotes(
        ref.read(noteRepositoryProvider),
        ref.read(notesRemoteProvider),
        forceOffline: ref.read(forceOfflineProvider),
      ),
    );
    ref.invalidate(notesProvider);
  }
}

final syncProvider = AsyncNotifierProvider<SyncNotifier, SyncResult?>(
  SyncNotifier.new,
  retry: (retryCount, error) => null,
);

// ---------- Cache posts (cache-first) ----------

final postsCacheProvider = Provider<PostsCache>(
  (ref) => PostsCache(ref.watch(dioProvider)),
);

class CachedPostsState {
  const CachedPostsState({
    required this.snapshot,
    this.refreshing = false,
    this.lastError,
  });

  final PostsSnapshot snapshot;
  final bool refreshing;
  final Object? lastError;
}

class CachedPostsNotifier extends AsyncNotifier<CachedPostsState> {
  @override
  Future<CachedPostsState> build() async {
    final cache = ref.watch(postsCacheProvider);
    final offline = ref.watch(forceOfflineProvider);
    // 1. Kembalikan cache segera agar UI tidak kosong saat offline.
    final cached = await cache.readCachedPosts();
    // 2. Segarkan di background (tidak di-await).
    if (!offline) Future.microtask(refresh);
    return CachedPostsState(snapshot: cached, refreshing: !offline);
  }

  Future<void> refresh() async {
    final current = state.value;
    if (current == null) return;
    if (ref.read(forceOfflineProvider)) {
      state = AsyncData(
        CachedPostsState(
          snapshot: current.snapshot,
          lastError: const OfflineException(),
        ),
      );
      return;
    }
    state = AsyncData(
      CachedPostsState(snapshot: current.snapshot, refreshing: true),
    );
    try {
      final fresh = await ref.read(postsCacheProvider).refreshFromNetwork();
      state = AsyncData(CachedPostsState(snapshot: fresh));
    } catch (e) {
      state = AsyncData(
        CachedPostsState(snapshot: current.snapshot, lastError: e),
      );
    }
  }
}

final cachedPostsProvider =
    AsyncNotifierProvider<CachedPostsNotifier, CachedPostsState>(
      CachedPostsNotifier.new,
      retry: (retryCount, error) => null,
    );
