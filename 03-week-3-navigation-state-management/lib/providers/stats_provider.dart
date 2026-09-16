import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/todo.dart';
import 'todo_provider.dart';

class StatsException implements Exception {
  const StatsException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Simulasi server statistik: delay 2 detik dan peluang gagal 30%.
/// `Random` dan delay disuntikkan agar test tidak bergantung peluang/waktu.
class StatsSimulator {
  StatsSimulator({
    Random? random,
    this.delay = const Duration(seconds: 2),
    this.failureRate = 0.3,
  }) : _random = random ?? Random();

  final Random _random;
  final Duration delay;
  final double failureRate;

  Future<TodoStats> fetch(List<Todo> todos, {bool forceFailure = false}) async {
    await Future<void>.delayed(delay);
    if (forceFailure || _random.nextDouble() < failureRate) {
      throw const StatsException('Server statistik tidak merespons.');
    }
    return TodoStats.from(todos);
  }
}

final statsSimulatorProvider = Provider<StatsSimulator>(
  (ref) => StatsSimulator(),
);

/// Saklar demo untuk memaksa state error tanpa mengubah kode.
class ForceStatsFailureNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final forceStatsFailureProvider =
    NotifierProvider<ForceStatsFailureNotifier, bool>(
      ForceStatsFailureNotifier.new,
    );

class StatsNotifier extends AsyncNotifier<TodoStats> {
  @override
  Future<TodoStats> build() {
    final todos = ref.watch(todoListProvider);
    final forceFailure = ref.watch(forceStatsFailureProvider);
    return ref
        .watch(statsSimulatorProvider)
        .fetch(todos, forceFailure: forceFailure);
  }
}

final statsProvider = AsyncNotifierProvider<StatsNotifier, TodoStats>(
  StatsNotifier.new,
  // Riverpod 3 mencoba ulang otomatis saat error. Dimatikan agar state
  // error benar-benar tampil dan pengguna memilih kapan mencoba lagi.
  retry: (retryCount, error) => null,
);
