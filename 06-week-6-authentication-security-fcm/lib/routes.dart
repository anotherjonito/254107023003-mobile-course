/// Satu sumber string rute untuk GoRouter dan deep link FCM.
abstract final class Routes {
  static const login = '/login';
  static const home = '/';
  static const notifications = '/notifikasi';
  static const announcementPattern = '/pengumuman/:id';
  static String announcement(int id) => '/pengumuman/$id';
}

final _announcementRoute = RegExp(r'^/pengumuman/[1-9]\d{0,8}$');

/// Hanya rute milik aplikasi yang boleh dibuka dari notifikasi/deep link.
bool isKnownRoute(String route) =>
    route == Routes.home ||
    route == Routes.notifications ||
    _announcementRoute.hasMatch(route);
