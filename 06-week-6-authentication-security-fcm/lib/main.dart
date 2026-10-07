import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'messaging/push_service.dart';
import 'providers/announcement_providers.dart';
import 'providers/auth_provider.dart';
import 'router.dart';

/// FCM hanya diaktifkan bila `google-services.json` sudah dipasang:
/// `flutter run --dart-define=ENABLE_FCM=true`
const enableFcm = bool.fromEnvironment('ENABLE_FCM');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  late final ProviderContainer container;
  GoRouter? router;
  final push = PushService(
    onRoute: (route) => router?.go(route),
    registerToken: (token) =>
        container.read(announcementRepositoryProvider).registerDevice(token),
    unregisterToken: (token) =>
        container.read(announcementRepositoryProvider).unregisterDevice(token),
  );
  container = ProviderContainer(
    overrides: [pushServiceProvider.overrideWithValue(push)],
  );

  // Status login dibaca dulu agar redirect pertama sudah benar.
  await container.read(authStateProvider.future);
  router = container.read(routerProvider);

  await push.initLocalNotifications();
  if (enableFcm) await push.initFirebase();

  runApp(
    UncontrolledProviderScope(container: container, child: const CampusApp()),
  );

  // Terminated → dibuka dari notifikasi: navigasi setelah router siap.
  final launchRoute = await push.launchRoute();
  if (launchRoute != null) {
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => router?.go(launchRoute),
    );
  }
}

class CampusApp extends ConsumerWidget {
  const CampusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Campus Notify',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),
      routerConfig: ref.watch(routerProvider),
    );
  }
}
