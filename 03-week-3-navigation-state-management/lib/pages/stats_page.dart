import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/todo.dart';
import '../providers/stats_provider.dart';

class StatsPage extends ConsumerWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(statsProvider);
    final forceFailure = ref.watch(forceStatsFailureProvider);

    final Widget body;
    if (stats.hasError && !stats.isLoading) {
      body = _ErrorView(
        message: '${stats.error}',
        onRetry: () => ref.invalidate(statsProvider),
      );
    } else if (stats.value case final value?) {
      body = Column(
        children: [
          // Data lama tetap tampil saat refresh, hanya ada indikator tipis.
          if (stats.isLoading) const LinearProgressIndicator(),
          Expanded(child: _StatsList(stats: value)),
        ],
      );
    } else {
      body = const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Memuat statistik…'),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik'),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh),
            // invalidate menjalankan ulang build(); Riverpod tetap menyimpan
            // nilai lama di AsyncLoading sehingga data tidak hilang.
            onPressed: stats.isLoading
                ? null
                : () => ref.invalidate(statsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Simulasi server gagal'),
            subtitle: const Text('Untuk menguji state error'),
            value: forceFailure,
            onChanged: (value) =>
                ref.read(forceStatsFailureProvider.notifier).set(value),
          ),
          const Divider(height: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _StatsList extends StatelessWidget {
  const _StatsList({required this.stats});

  final TodoStats stats;

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.list_alt),
          title: const Text('Total tugas'),
          trailing: Text('${stats.total}'),
        ),
        ListTile(
          leading: const Icon(Icons.check_circle_outline),
          title: const Text('Selesai'),
          trailing: Text('${stats.done} (${stats.completionPercent}%)'),
        ),
        ListTile(
          leading: const Icon(Icons.pending_actions),
          title: const Text('Tersisa'),
          trailing: Text('${stats.remaining}'),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text('Gagal memuat: $message', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}
