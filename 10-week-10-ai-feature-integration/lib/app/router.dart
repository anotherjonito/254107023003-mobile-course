import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/routes.dart';
import '../features/announcements/presentation/pages/announcement_page.dart';
import '../features/announcements/presentation/pages/home_page.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/providers/auth_providers.dart';
import '../features/notifications/presentation/pages/notification_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  // Jembatan Riverpod → Listenable agar redirect dievaluasi ulang
  // setiap status login berubah (login, logout, refresh gagal).
  final auth = ValueNotifier<bool>(ref.read(authStateProvider).value ?? false);
  ref.listen(authStateProvider, (_, next) => auth.value = next.value ?? false);
  ref.onDispose(auth.dispose);

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: auth,
    redirect: (context, state) {
      final loggedIn = auth.value;
      final goingLogin = state.matchedLocation == Routes.login;
      if (!loggedIn && !goingLogin) {
        // Simpan tujuan (mis. dari notifikasi) agar dibuka setelah login.
        final from = state.uri.path;
        return from == Routes.home
            ? Routes.login
            : Uri(
                path: Routes.login,
                queryParameters: {'from': from},
              ).toString();
      }
      if (loggedIn && goingLogin) {
        final from = state.uri.queryParameters['from'];
        return from != null && isKnownRoute(from) ? from : Routes.home;
      }
      return null;
    },
    routes: [
      GoRoute(path: Routes.login, builder: (_, _) => const LoginPage()),
      // Detail dan notifikasi di-nest di bawah '/': deep link dari
      // notifikasi membangun stack Beranda → Detail.
      GoRoute(
        path: Routes.home,
        builder: (_, _) => const HomePage(),
        routes: [
          GoRoute(
            path: Routes.notifications.substring(1),
            builder: (_, _) => const NotificationPage(),
          ),
          GoRoute(
            path: Routes.announcementPattern.substring(1),
            builder: (_, state) => AnnouncementPage(
              id: int.tryParse(state.pathParameters['id']!) ?? 0,
            ),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
