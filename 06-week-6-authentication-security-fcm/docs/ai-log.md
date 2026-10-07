# AI Prompt Challenge — Minggu 6

AI dipakai untuk draf awal `PushService` (bagian AI Challenge). Semua bagian draf saya cek dengan checklist, perbaiki, lalu uji di emulator.

## 1. Prompt

```text
Aplikasi Flutter Campus Notification App.
Stack: firebase_messaging, flutter_local_notifications,
flutter_secure_storage, go_router, Riverpod.
Buatkan PushService dengan:
- requestPermission + getToken + onTokenRefresh (kirim ke POST /devices)
- onMessage (tampilkan local notification manual)
- onMessageOpenedApp + getInitialMessage (navigasi ke data.route)
- subscribe/unsubscribe topic pengumuman-kampus
- background handler top-level dengan @pragma('vm:entry-point')
Tandai bagian yang BERBEDA untuk Android 13+ vs iOS,
dan bagian yang tidak boleh mengakses BuildContext.
```

## 2. Output awal AI (dipersingkat)

```dart
@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print('Background message: ${message.messageId}');
}

class PushService {
  final _fcm = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();
  final GlobalKey<NavigatorState> navigatorKey;
  PushService(this.navigatorKey);

  Future<void> init() async {
    // Android 13+ & iOS: minta izin
    await _fcm.requestPermission(alert: true, badge: true, sound: true);
    final token = await _fcm.getToken();
    print('FCM Token: $token');
    await Dio().post('https://api.kampus.ac.id/devices?token=$token');

    _fcm.onTokenRefresh.listen((newToken) {
      print('Token refreshed: $newToken');
    });

    await _local.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));

    FirebaseMessaging.onMessage.listen((message) {
      _local.show(0, message.notification?.title,
          message.notification?.body, const NotificationDetails(
            android: AndroidNotificationDetails('default', 'Default')));
    });

    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
    final initial = await _fcm.getInitialMessage();
    if (initial != null) _handleMessage(initial);

    await _fcm.subscribeToTopic('pengumuman-kampus');
    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
  }

  void _handleMessage(RemoteMessage message) {
    // TIDAK boleh dipanggil dari background isolate
    navigatorKey.currentContext!.go(message.data['route']);
  }
}
```

## 3. AI Verification Checklist

| Pertanyaan checklist | Temuan pada draf AI | Perbaikan saya |
| --- | --- | --- |
| Background handler top-level + `@pragma('vm:entry-point')`? | Ya. | Diterima (`firebaseMessagingBackgroundHandler` di `lib/messaging/push_service.dart`). `print` dihapus. |
| `onTokenRefresh` benar-benar mengirim ke backend? | **Tidak**, hanya `print`. Backend akan menyimpan token basi setelah reinstall/clear data. | Listener memanggil `registerToken` (POST `/devices`) lewat repository yang sama dengan token awal. |
| Foreground memakai local notification manual? | Ya, tetapi dengan API lama `show(0, title, body, details)` (positional). Di `flutter_local_notifications` 23 parameternya **named** (`show(id:, title:, ...)`), sehingga draf ini tidak bisa dikompilasi. `payload` juga tidak diisi, jadi klik banner foreground tidak tahu tujuan. | Memakai API 23 (`initialize(settings: ...)`, `show(id:, ..., payload: route)`), dicek langsung di source package. |
| Klik dari tiga state masuk ke rute yang benar? | `navigatorKey.currentContext!.go(message.data['route'])`: crash jika `route` null, dan route dari payload dipakai mentah tanpa validasi (bisa berisi rute apa pun). `getInitialMessage` dipanggil sebelum router siap dan sebelum status login diketahui. | Fungsi murni `routeFromMessage` hanya menerima rute milik aplikasi (`/`, `/notifikasi`, `/pengumuman/<id>`). Navigasi lewat callback `onRoute` (tanpa BuildContext). Rute awal dibaca setelah `runApp`, lalu redirect GoRouter menyimpan tujuan di `?from=` bila belum login. |
| Token/secret tidak di-hardcode dan tidak di-log penuh? | `print('FCM Token: $token')` mencetak token penuh. Token dikirim di **query URL** (`/devices?token=...`) sehingga bisa tercatat di log server/proxy. URL backend di-hardcode. | Semua `print` dihapus. Token hanya ditampilkan 12 karakter (`maskToken`). Token dikirim di body POST (test `token FCM dikirim di body POST /devices, bukan di URL`). URL backend dari `--dart-define=CAMPUS_API` dan wajib HTTPS. |
| Android 13+ vs iOS ditandai? | Hanya komentar umum. | Android 13+ butuh izin runtime `POST_NOTIFICATIONS` (manifest + `requestNotificationsPermission`). iOS butuh APNs key + capability Push di Xcode, tidak dikerjakan karena target saya Android. |
| Lain-lain | Subscribe topik setiap start, tidak pernah unsubscribe. `Dio()` baru tanpa header Authorization, sehingga backend tidak tahu token milik user siapa. | `disable()` saat logout: unsubscribe topik, `DELETE /devices`, `deleteToken()`. Registrasi lewat Dio yang sama (Bearer + refresh). |

## 4. Matriks pengujian tiga app state

Payload yang dipakai sama dengan contoh codelab: `notification.title = "Jadwal kuliah berubah"`, `notification.body = "Kelas Mobile pindah ke Ruang A2 jam 13.00"`, `data.route = "/pengumuman/3"`.

**A. Alur klik dengan notifikasi lokal (sudah diuji di emulator Pixel 10 Pro, Android 17).** Tombol "Kirim notifikasi uji (5 dtk)" menampilkan notifikasi dengan payload di atas. Handler klik yang dipakai sama dengan banner foreground FCM (`onDidReceiveNotificationResponse`) dan launch details (`getNotificationAppLaunchDetails`).

| State | Cara uji | Hasil |
| --- | --- | --- |
| Foreground | Tetap di halaman Notifikasi, tunggu 5 detik | Banner heads-up muncul; klik → `Pengumuman #3` |
| Background | Tekan Home setelah menekan tombol | Banner muncul di home screen; klik → aplikasi kembali ke `Pengumuman #3`, tombol back ke daftar |
| Terminated | Tunggu notifikasi muncul, `adb shell am kill` (PID hilang), lalu klik dari notification shade | Aplikasi cold start (PID baru) dan langsung membuka `Pengumuman #3` |

**B. Pengiriman FCM sungguhan dari Firebase Console: belum diuji.** Project ini belum punya `google-services.json` dari project Firebase saya, sehingga `Firebase.initializeApp()` tidak dijalankan (halaman Notifikasi menampilkan "FCM tidak aktif"). Langkah untuk menyelesaikannya ada di README bagian "Mengaktifkan FCM".

## 5. Hasil testing

`flutter analyze`: No issues found. `flutter test`: 18 test lulus, termasuk `routeFromMessage` (rute luar ditolak), refresh 401 sekali, dua 401 bersamaan → satu refresh, refresh mati → token dihapus, token di body POST, guard login, dan deep link setelah login.
