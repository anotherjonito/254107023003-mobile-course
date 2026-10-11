import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'pages/note_detail_page.dart';
import 'pages/notes_page.dart';
import 'pages/posts_cache_page.dart';
import 'pages/settings_page.dart';

abstract final class Routes {
  static const home = '/';
  static const posts = '/posts';
  static const settings = '/settings';
  static String noteDetail(int id) => '/note/$id';
}

GoRouter createRouter({String initialLocation = Routes.home}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => Scaffold(
        body: shell,
        bottomNavigationBar: NavigationBar(
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (index) => shell.goBranch(
            index,
            initialLocation: index == shell.currentIndex,
          ),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.note), label: 'Catatan'),
            NavigationDestination(icon: Icon(Icons.article), label: 'Posts'),
            NavigationDestination(
              icon: Icon(Icons.settings),
              label: 'Pengaturan',
            ),
          ],
        ),
      ),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.home,
              builder: (context, state) => const NotesPage(),
              routes: [
                GoRoute(
                  path: 'note/:id',
                  builder: (context, state) {
                    final id = int.tryParse(state.pathParameters['id'] ?? '');
                    return id == null
                        ? const Scaffold(
                            body: Center(child: Text('ID tidak valid')),
                          )
                        : NoteDetailPage(id: id);
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.posts,
              builder: (context, state) => const PostsCachePage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.settings,
              builder: (context, state) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
  ],
);
