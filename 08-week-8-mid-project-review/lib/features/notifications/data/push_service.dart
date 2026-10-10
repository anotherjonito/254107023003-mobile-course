import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../core/format.dart';
import '../../../core/routes.dart';
import '../domain/repositories/device_repository.dart';

/// Wajib top-level + entry-point: berjalan di isolate terpisah.
/// Tidak boleh mengakses BuildContext / Riverpod; navigasi terjadi saat klik.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

const topicPengumuman = 'pengumuman-kampus';

const _channel = AndroidNotificationDetails(
  'pengumuman',
  'Pengumuman Kampus',
  channelDescription: 'Notifikasi pengumuman dari kampus',
  importance: Importance.high,
  priority: Priority.high,
);

/// Semua akses FCM + notifikasi lokal. Tidak menyimpan BuildContext:
/// navigasi diteruskan lewat callback [onRoute].
class PushService extends ChangeNotifier {
  PushService({
    required this.onRoute,
    required this.devices,
    FlutterLocalNotificationsPlugin? local,
  }) : _local = local ?? FlutterLocalNotificationsPlugin();

  final void Function(String route) onRoute;

  /// Dibaca saat dipakai (bukan saat konstruksi) karena container Riverpod
  /// baru dibuat setelah PushService.
  final DeviceRepository Function() devices;
  final FlutterLocalNotificationsPlugin _local;

  final _subscriptions = <StreamSubscription<dynamic>>[];
  StreamSubscription<String>? _tokenRefresh;

  bool fcmReady = false;
  String? fcmUnavailableReason =
      'Tidak diaktifkan: pasang google-services.json lalu jalankan dengan '
      '--dart-define=ENABLE_FCM=true';
  bool? permissionGranted;
  String? _token;
  bool subscribed = false;
  final events = <String>[];

  String get tokenPreview => maskToken(_token);

  void _event(String message) {
    events.insert(0, message);
    notifyListeners();
  }

  Future<void> initLocalNotifications() async {
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      // Klik banner saat aplikasi hidup (foreground/background).
      onDidReceiveNotificationResponse: (response) {
        final route = routeFromPayload(response.payload);
        if (route != null) onRoute(route);
      },
    );
  }

  /// Rute jika aplikasi dibuka dari notifikasi saat terminated.
  Future<String?> launchRoute() async {
    final details = await _local.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp ?? false) {
      return routeFromPayload(details!.notificationResponse?.payload);
    }
    if (!fcmReady) return null;
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    return initial == null ? null : routeFromMessage(initial.data);
  }

  Future<void> initFirebase() async {
    try {
      await Firebase.initializeApp();
    } catch (e) {
      fcmReady = false;
      fcmUnavailableReason =
          'Firebase belum dikonfigurasi (google-services.json tidak ada)';
      notifyListeners();
      return;
    }
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    // Foreground: sistem tidak menampilkan banner, jadi tampilkan manual.
    _subscriptions.add(
      FirebaseMessaging.onMessage.listen((message) {
        _event('onMessage (foreground) → banner lokal');
        showLocal(
          title: message.notification?.title ?? 'Pengumuman',
          body: message.notification?.body ?? '',
          route: routeFromMessage(message.data),
        );
      }),
    );
    // Background → diklik.
    _subscriptions.add(
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        _event('onMessageOpenedApp → ${routeFromMessage(message.data)}');
        onRoute(routeFromMessage(message.data));
      }),
    );
    fcmReady = true;
    fcmUnavailableReason = null;
    notifyListeners();
  }

  /// Android 13+ butuh izin runtime POST_NOTIFICATIONS. iOS butuh izin
  /// lewat FirebaseMessaging + APNs (tidak dikonfigurasi di proyek ini).
  Future<bool> requestPermission() async {
    final android = _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    var granted = await android?.requestNotificationsPermission() ?? true;
    if (fcmReady) {
      final settings = await FirebaseMessaging.instance.requestPermission();
      granted =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;
    }
    permissionGranted = granted;
    _event(granted ? 'Izin notifikasi diberikan' : 'Izin notifikasi ditolak');
    return granted;
  }

  /// getToken → kirim ke backend → pantau onTokenRefresh → subscribe topik.
  Future<void> enable() async {
    if (!await requestPermission()) return;
    if (!fcmReady) {
      _event('FCM tidak aktif: ${fcmUnavailableReason ?? '-'}');
      return;
    }
    final messaging = FirebaseMessaging.instance;
    final token = await messaging.getToken();
    if (token != null) await _register(token);
    await _tokenRefresh?.cancel();
    _tokenRefresh = messaging.onTokenRefresh.listen((fresh) async {
      _event('onTokenRefresh: token baru diterima');
      await _register(fresh);
    });
    await messaging.subscribeToTopic(topicPengumuman);
    subscribed = true;
    _event('Subscribe topik $topicPengumuman');
  }

  Future<void> _register(String token) async {
    _token = token;
    final failure = await devices().register(token);
    _event(
      failure == null
          ? 'Token ${maskToken(token)} terkirim ke POST /devices'
          : 'Gagal mengirim token: ${failure.message}',
    );
  }

  /// Dipanggil saat logout: token tidak boleh tertinggal di akun lama.
  Future<void> disable() async {
    await _tokenRefresh?.cancel();
    _tokenRefresh = null;
    if (!fcmReady) return;
    final messaging = FirebaseMessaging.instance;
    await messaging.unsubscribeFromTopic(topicPengumuman);
    subscribed = false;
    final token = _token;
    if (token != null) await devices().unregister(token);
    await messaging.deleteToken();
    _token = null;
    _event('Token dicabut dan topik berhenti');
  }

  Future<void> showLocal({
    required String title,
    required String body,
    required String route,
  }) => _local.show(
    id: DateTime.now().millisecondsSinceEpoch & 0x7fffffff,
    title: title,
    body: body,
    notificationDetails: const NotificationDetails(android: _channel),
    payload: route,
  );

  /// Uji alur klik tanpa server: payload sama dengan pesan FCM contoh
  /// (`data.route = /pengumuman/3`). Jeda memberi waktu untuk menekan Home.
  Future<void> sendTestNotification({
    Duration delay = const Duration(seconds: 5),
  }) async {
    _event('Notifikasi uji dijadwalkan ${delay.inSeconds} detik lagi');
    await Future<void>.delayed(delay);
    await showLocal(
      title: 'Jadwal kuliah berubah',
      body: 'Kelas Mobile pindah ke Ruang A2 jam 13.00',
      route: Routes.announcement(3),
    );
    _event('Notifikasi uji tampil (route ${Routes.announcement(3)})');
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _tokenRefresh?.cancel();
    super.dispose();
  }
}
