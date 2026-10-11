import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'data/providers.dart';
import 'routes.dart';

void main() => runApp(const ProviderScope(child: OfflineNotesApp()));

class OfflineNotesApp extends ConsumerStatefulWidget {
  const OfflineNotesApp({this.initialLocation = Routes.home, super.key});

  final String initialLocation;

  @override
  ConsumerState<OfflineNotesApp> createState() => _OfflineNotesAppState();
}

class _OfflineNotesAppState extends ConsumerState<OfflineNotesApp> {
  late final GoRouter _router = createRouter(
    initialLocation: widget.initialLocation,
  );

  @override
  void initState() {
    super.initState();
    // Catat waktu buka saat start, bukan saat tab Pengaturan pertama dibuka.
    ref.read(lastOpenedProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = ref.watch(darkModeProvider).value ?? false;
    return MaterialApp.router(
      title: 'Offline Notes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.deepOrange, useMaterial3: true),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.deepOrange,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      routerConfig: _router,
    );
  }
}
