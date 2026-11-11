import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../core/format.dart';
import 'mock_auth_api.dart';

/// Backend kampus tiruan di memori (adapter Dio), dipakai ketika aplikasi
/// dijalankan tanpa `--dart-define=CAMPUS_API=...`.
///
/// Kontrak yang sama harus disediakan backend sungguhan:
/// GET /announcements, GET /announcements/:id, POST /devices, DELETE /devices.
class MockCampusBackend implements HttpClientAdapter {
  MockCampusBackend({
    DateTime Function()? clock,
    this.latency = const Duration(milliseconds: 300),
    List<Map<String, Object>>? announcements,
  }) : _clock = clock ?? DateTime.now,
       announcements = announcements ?? defaultAnnouncements;

  final DateTime Function() _clock;
  final Duration latency;
  final List<Map<String, Object>> announcements;

  /// Token FCM tersimpan di "server" (hanya di memori).
  final devices = <String>{};

  /// Log aman untuk ditampilkan: token selalu dipotong.
  final log = <String>[];

  static final defaultAnnouncements = <Map<String, Object>>[
    {
      'id': 1,
      'title': 'Jadwal praktikum Mobile minggu depan',
      'body': 'Praktikum Pemrograman Mobile tetap di Lab 7.2 pukul 07.00.',
      'category': 'Akademik',
      'published_at': '2026-09-28T07:00:00Z',
    },
    {
      'id': 2,
      'title': 'Peminjaman laboratorium untuk project',
      'body':
          'Pengajuan peminjaman lab dibuka sampai Jumat melalui admin jurusan.',
      'category': 'Fasilitas',
      'published_at': '2026-09-29T09:30:00Z',
    },
    {
      'id': 3,
      'title': 'Jadwal kuliah berubah',
      'body': 'Kelas Mobile pindah ke Ruang A2 jam 13.00.',
      'category': 'Akademik',
      'published_at': '2026-09-30T06:15:00Z',
    },
    {
      'id': 4,
      'title': 'Pengumpulan laporan mingguan',
      'body':
          'Laporan codelab minggu 6 dikumpulkan lewat repository portfolio.',
      'category': 'Tugas',
      'published_at': '2026-10-01T10:00:00Z',
    },
    {
      'id': 5,
      'title': 'Seminar keamanan aplikasi mobile',
      'body': 'Seminar OWASP Mobile Top 10 di Aula Pertamina, Sabtu 08.00.',
      'category': 'Kegiatan',
      'published_at': '2026-10-02T08:00:00Z',
    },
  ];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(latency);
    final header = options.headers['Authorization'];
    final token = header is String && header.startsWith('Bearer ')
        ? header.substring(7)
        : null;
    if (!MockToken.isValid(token, _clock(), kind: 'access')) {
      return _json(401, {'message': 'Access token tidak valid/kedaluwarsa'});
    }

    final path = options.uri.path;
    final method = options.method.toUpperCase();
    if (method == 'GET' && path == '/announcements') {
      return _json(200, announcements);
    }
    final detail = RegExp(r'^/announcements/(\d+)$').firstMatch(path);
    if (method == 'GET' && detail != null) {
      final id = int.parse(detail.group(1)!);
      for (final row in announcements) {
        if (row['id'] == id) return _json(200, row);
      }
      return _json(404, {'message': 'Pengumuman tidak ditemukan'});
    }
    if (path == '/devices') {
      final data = options.data;
      final fcmToken = data is Map ? data['fcm_token'] : null;
      if (fcmToken is! String || fcmToken.isEmpty) {
        return _json(400, {'message': 'fcm_token wajib'});
      }
      if (method == 'POST') {
        devices.add(fcmToken);
        log.add('POST /devices ${maskToken(fcmToken)}');
        return _json(201, {'registered': true});
      }
      if (method == 'DELETE') {
        devices.remove(fcmToken);
        log.add('DELETE /devices ${maskToken(fcmToken)}');
        return _json(200, {'registered': false});
      }
    }
    return _json(404, {'message': 'Endpoint tidak ada'});
  }

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
