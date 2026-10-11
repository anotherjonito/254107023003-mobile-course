import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/providers.dart';
import '../format.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final darkMode = ref.watch(darkModeProvider);
    final lastOpened = ref.watch(lastOpenedProvider);
    final offline = ref.watch(forceOfflineProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Tema gelap'),
            subtitle: const Text('Disimpan di SharedPreferences'),
            value: darkMode.value ?? false,
            onChanged: darkMode.isLoading
                ? null
                : (_) => ref.read(darkModeProvider.notifier).toggle(),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Terakhir dibuka'),
            subtitle: Text(
              lastOpened.when(
                loading: () => 'Memuat…',
                error: (_, _) => 'Tidak terbaca',
                data: (value) => value == null
                    ? 'Ini pertama kali aplikasi dibuka'
                    : shortDateTime(value),
              ),
            ),
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.cloud_off),
            title: const Text('Simulasi offline'),
            subtitle: const Text(
              'Sync dan refresh posts ditolak tanpa bergantung Wi-Fi',
            ),
            value: offline,
            onChanged: (value) =>
                ref.read(forceOfflineProvider.notifier).set(value),
          ),
        ],
      ),
    );
  }
}
