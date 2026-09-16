import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'pages/shell_page.dart';
import 'pages/stats_page.dart';
import 'pages/todo_detail_page.dart';
import 'pages/todo_page.dart';

abstract final class Routes {
  static const home = '/';
  static const stats = '/stats';
  static String todoDetail(int id) => '/todo/$id';
}

GoRouter createRouter({String initialLocation = Routes.home}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => ShellPage(navigationShell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (context, state) => const TodoPage(),
              routes: [
                GoRoute(
                  path: 'todo/:id',
                  builder: (context, state) => TodoDetailPage(
                    id: int.tryParse(state.pathParameters['id'] ?? ''),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.stats,
              builder: (context, state) => const StatsPage(),
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(title: const Text('Halaman tidak ditemukan')),
    body: Center(child: Text('Tidak ada rute untuk ${state.uri.path}')),
  ),
);
