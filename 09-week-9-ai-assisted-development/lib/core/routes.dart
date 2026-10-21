/// Satu sumber string rute untuk GoRouter dan deep link notifikasi.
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

/// `data` payload FCM / payload notifikasi lokal → rute aman.
String routeFromMessage(Map<String, dynamic> data) {
  final raw = data['route'];
  if (raw is! String || raw.trim().isEmpty) return Routes.home;
  final trimmed = raw.trim();
  final route = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return isKnownRoute(route) ? route : Routes.home;
}

String? routeFromPayload(String? payload) =>
    payload == null ? null : routeFromMessage({'route': payload});
