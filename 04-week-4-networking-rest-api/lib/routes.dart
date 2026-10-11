import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'pages/paged_post_page.dart';
import 'pages/post_detail_page.dart';
import 'pages/post_list_page.dart';

abstract final class Routes {
  static const home = '/';
  static const allPosts = '/semua';
  static String postDetail(int id) => '/post/$id';
}

GoRouter createRouter({String initialLocation = Routes.home}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: Routes.home,
      builder: (context, state) => const PagedPostPage(),
    ),
    GoRoute(
      path: Routes.allPosts,
      builder: (context, state) => const PostListPage(),
    ),
    GoRoute(
      path: '/post/:id',
      builder: (context, state) {
        final id = int.tryParse(state.pathParameters['id'] ?? '');
        if (id == null) {
          return const Scaffold(
            body: Center(child: Text('ID post tidak valid')),
          );
        }
        return PostDetailPage(id: id);
      },
    ),
  ],
);
