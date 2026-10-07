import '../routes.dart';

/// Mengubah `data` payload FCM / payload notifikasi lokal menjadi rute.
/// Fungsi murni agar bisa diuji tanpa Firebase. Rute yang tidak dikenal
/// (mis. URL luar) diarahkan ke beranda.
String routeFromMessage(Map<String, dynamic> data) {
  final raw = data['route'];
  if (raw is! String || raw.trim().isEmpty) return Routes.home;
  final trimmed = raw.trim();
  final route = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return isKnownRoute(route) ? route : Routes.home;
}

String? routeFromPayload(String? payload) =>
    payload == null ? null : routeFromMessage({'route': payload});
