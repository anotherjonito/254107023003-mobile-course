# Minggu 6 — Authentication, Security & FCM

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#06 Authentication, Security & FCM](https://jti-polinema.github.io/flutter-codelab/06-minggu-6-authentication-security-fcm/index.html) |

## Tujuan

Membangun **Campus Notify**: login dengan guard route, token disimpan aman dan diperbarui otomatis, serta notifikasi pengumuman yang membuka halaman yang benar dari tiga app state (foreground, background, terminated).

## Fitur utama

- **Login** (mock auth yang siap diganti Firebase Auth) + validasi form. GoRouter `redirect`: belum login selalu ke `/login`, dan tujuan awal disimpan (`/login?from=/pengumuman/3`) lalu dibuka setelah login.
- **Token aman**: access + refresh token hanya di `flutter_secure_storage` (`TokenStore`). Tidak ada token di SharedPreferences, log, atau layar; halaman sesi hanya menampilkan 12 karakter.
- **Refresh otomatis**: interceptor Dio menangkap 401, menukar refresh token **sekali**, lalu mengulang request. Beberapa 401 bersamaan hanya memicu satu refresh. Jika refresh ikut kedaluwarsa, sesi dihapus dan pengguna kembali ke login.
- **Backend tiruan** (adapter Dio di memori) dengan kontrak `GET /announcements`, `GET /announcements/:id`, `POST/DELETE /devices`. Backend nyata bisa dipakai dengan `--dart-define=CAMPUS_API=https://...`.
- **PushService**: izin notifikasi Android 13+, `getToken` + `onTokenRefresh` → `POST /devices`, subscribe/unsubscribe topik `pengumuman-kampus`, `onMessage` → banner lokal, `onMessageOpenedApp`, `getInitialMessage`, background handler top-level. Logout mencabut token dan berhenti dari topik.
- **`routeFromMessage`** (fungsi murni): hanya rute milik aplikasi yang boleh dibuka dari payload.
- Halaman **Notifikasi & sesi** untuk pembuktian: token terpotong + masa berlaku, tombol membuat token kedaluwarsa, log refresh, status FCM, izin, dan notifikasi uji.

## Stack

Flutter 3.47.2, Dart 3.13.2, `flutter_riverpod` 3.5.0, `go_router` 18.1.5, `dio` 5.11.1, `flutter_secure_storage` 11.2.0, `firebase_core` 4.0.0, `firebase_messaging` 16.0.0, `flutter_local_notifications` 23.0.4.

`firebase_messaging` sengaja di 16.0.0: versi 17 menandai `getToken`/`onTokenRefresh` deprecated, sedangkan codelab memakai alur token tersebut.

## Struktur

```text
lib/
├── main.dart                 # container, PushService, launch route
├── router.dart               # GoRouter + redirect login
├── routes.dart               # konstanta rute + isKnownRoute
├── data/
│   ├── token_store.dart      # secure storage + maskToken
│   ├── auth_repository.dart  # mock auth + MockToken
│   ├── api_client.dart       # Dio + Bearer + refresh sekali
│   ├── api_errors.dart       # DioException → pesan ramah
│   ├── announcement_repository.dart
│   └── mock_campus_backend.dart
├── messaging/
│   ├── push_service.dart
│   └── route_from_message.dart
├── models/announcement.dart
├── providers/{auth_provider,announcement_providers}.dart
└── pages/{login,home,announcement,notification}_page.dart
test/
├── auth_push_test.dart       # routeFromMessage + sesi
├── api_client_test.dart      # refresh 401, single-flight, logout paksa
└── router_test.dart          # guard, deep link, back
docs/ai-log.md
```

## Cara menjalankan

```powershell
cd 06-week-6-authentication-security-fcm
flutter pub get
flutter run                   # mode demo, backend tiruan di memori
flutter analyze
flutter test
```

Login demo: email apa pun yang valid dan kata sandi minimal 6 karakter.

### Mengaktifkan FCM

1. Buat project Firebase, tambahkan aplikasi Android `id.ac.polinema.jti.campus_notify`.
2. Simpan `google-services.json` di `android/app/` (file ini ada di `.gitignore`, jangan di-commit), lalu terapkan plugin `com.google.gms.google-services` di Gradle.
3. Jalankan: `flutter run --dart-define=ENABLE_FCM=true --dart-define=CAMPUS_API=https://<backend-kampus>`.
4. Kirim pesan dari Firebase Console → Messaging dengan data `route = /pengumuman/3`.

## Hasil

| Login | Validasi | Daftar pengumuman | Detail |
| --- | --- | --- | --- |
| ![Login](screenshots/01-login.png) | ![Validasi](screenshots/02-validasi-login.png) | ![Daftar](screenshots/03-daftar-pengumuman.png) | ![Detail](screenshots/04-detail-pengumuman.png) |

| Token terpotong | 401 → refresh → request diulang | Refresh mati → kembali ke login |
| --- | --- | --- |
| ![Token](screenshots/05-token-terpotong.png) | ![Refresh](screenshots/06-refresh-otomatis-401.png) | ![Logout paksa](screenshots/15-refresh-mati-kembali-login.png) |

| Izin notifikasi Android 13+ | Status FCM + izin |
| --- | --- |
| ![Izin](screenshots/07-izin-notifikasi-android13.png) | ![Status](screenshots/08-status-fcm-dan-izin.png) |

### Tabel pengujian tiga app state

Payload: `title = "Jadwal kuliah berubah"`, `body = "Kelas Mobile pindah ke Ruang A2 jam 13.00"`, `data.route = "/pengumuman/3"`. Diuji dengan notifikasi lokal (tombol "Kirim notifikasi uji") di emulator Pixel 10 Pro, Android 17.

| State | Yang diharapkan | Cara uji | Hasil | Bukti |
| --- | --- | --- | --- | --- |
| Foreground | Banner lokal muncul, klik masuk ke `/pengumuman/3` | Tetap di aplikasi, tunggu 5 detik | Sesuai | ![FG banner](screenshots/09-foreground-banner-lokal.png) ![FG klik](screenshots/10-foreground-klik-ke-detail.png) |
| Background | Banner sistem muncul, klik masuk ke rute yang benar | Tekan Home, tunggu, klik banner | Sesuai, back kembali ke daftar | ![BG banner](screenshots/11-background-banner-lokal.png) ![BG klik](screenshots/12-background-klik-ke-detail.png) |
| Terminated | Aplikasi terbuka ke rute yang benar | Notifikasi muncul → `adb shell am kill` (PID hilang) → klik dari shade | Cold start (PID baru) langsung ke `Pengumuman #3` | ![Shade](screenshots/13-terminated-notifikasi-di-shade.png) ![TM klik](screenshots/14-terminated-klik-ke-detail.png) |

**Belum diuji: pengiriman FCM sungguhan dari Firebase Console.** Saya belum memasang `google-services.json`, sehingga halaman Notifikasi menampilkan "FCM tidak aktif" dan token FCM belum bisa diambil. Kode `getToken`/`onTokenRefresh`/`onMessage`/`onMessageOpenedApp`/`getInitialMessage` sudah ada di `PushService`, tetapi belum dibuktikan dengan pesan dari server. Bukti `screenshots/fcm-console-test.png` akan ditambahkan setelah Firebase dikonfigurasi.

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Keamanan

| Aturan | Penerapan |
| --- | --- |
| Token tidak di SharedPreferences | `TokenStore` → `flutter_secure_storage` (Keystore) |
| Token tidak di-log / di-screenshot penuh | Tidak ada `print`; `maskToken` 12 karakter; log backend tiruan juga terpotong |
| Refresh/FCM token tidak lewat query URL | Body POST (`POST /devices`), diuji |
| Tidak ada secret di kode | URL backend dari `--dart-define`, wajib HTTPS; `google-services.json` di `.gitignore` |
| Payload notifikasi tidak dipercaya mentah | `routeFromMessage` hanya menerima rute milik aplikasi |

## AI Prompt Challenge

Prompt, output awal AI, checklist, dan matriks uji ada di [docs/ai-log.md](docs/ai-log.md). Ringkasnya:

| Temuan pada draf AI | Perbaikan |
| --- | --- |
| `onTokenRefresh` hanya `print` | Token baru dikirim ke `POST /devices` |
| `local.show(0, ...)` API lama, tidak bisa dikompilasi di v23, tanpa payload | API named v23 + `payload: route` |
| Token FCM dicetak penuh dan dikirim di query URL | Tanpa log, dikirim di body POST, ditampilkan terpotong |
| `navigatorKey.currentContext!.go(data['route'])` tanpa validasi | `routeFromMessage` + callback `onRoute` tanpa BuildContext |
| Tidak ada unsubscribe saat logout | `disable()` → unsubscribe, `DELETE /devices`, `deleteToken()` |

## Refactoring challenge

- [x] Semua string rute di `lib/routes.dart`, dipakai GoRouter dan `routeFromMessage`.
- [x] Parsing payload → rute di fungsi murni `routeFromMessage(Map<String, dynamic> data)`, diuji tanpa Firebase.
- [x] Pemetaan `DioException` → pesan ramah (401, timeout, offline) di `lib/data/api_errors.dart`.

## Testing

18 test lulus, `flutter analyze` tanpa issue.

| File | Isi |
| --- | --- |
| `auth_push_test.dart` | 3 test `routeFromMessage` dari codelab + rute luar/tak dikenal ditolak; sesi: belum login, login valid menyimpan token, login gagal, logout menghapus token; `maskToken` |
| `api_client_test.dart` | 401 → refresh sekali → retry; dua 401 bersamaan → satu refresh; refresh kedaluwarsa → token dihapus + sesi berakhir; 404 tidak memicu refresh; token FCM di body POST |
| `router_test.dart` | Guard ke `/login`, validasi form, login → daftar → detail → logout, deep link saat logout → login → detail, back dari detail hasil notifikasi |

## Bug yang saya temukan saat uji di emulator

- **Back dari detail yang dibuka dari notifikasi langsung keluar aplikasi.** Rute `/pengumuman/:id` awalnya top-level, sehingga `router.go()` mengganti seluruh stack. Rute sekarang di-nest di bawah `/` (URL sama), sehingga stack menjadi Beranda → Detail. Ada test `back dari detail hasil notifikasi kembali ke daftar`.
- **Masa berlaku refresh token hanya menampilkan jam**, padahal berlaku 7 hari. Sekarang menampilkan tanggal + jam.

## Checklist verifikasi mandiri

- [x] Token hanya di `flutter_secure_storage`, tidak di SharedPreferences/log/screenshot penuh.
- [x] 401 memicu refresh sekali lalu retry; refresh mati memaksa login ulang (test + screenshot 06, 15).
- [x] Ketiga app state teruji dengan tabel bukti untuk alur klik notifikasi (notifikasi lokal). Pengiriman dari Firebase Console belum.
- [x] Topik untuk broadcast (`pengumuman-kampus`), token perangkat untuk pesan personal (`POST /devices`).
- [x] `flutter analyze` bersih dan semua test lulus.

## Refleksi

**Mengapa refresh token tidak boleh di SharedPreferences?** SharedPreferences adalah file XML biasa di folder aplikasi. Di perangkat yang di-root, backup, atau aplikasi berbahaya dengan akses file, isinya terbaca. Refresh token berumur 7 hari, jadi siapa pun yang memilikinya bisa terus meminta access token baru atas nama pengguna tanpa kata sandi.

**Jika `onTokenRefresh` diabaikan satu semester.** Token FCM berubah setelah reinstall, clear data, atau rotasi oleh Google. Backend tetap menyimpan token lama, sehingga pesan personal (nilai, tagihan) diam-diam tidak pernah sampai, dan tidak ada error yang terlihat di aplikasi.

**Topik vs token perangkat.** Topik untuk broadcast yang sama ke banyak orang, misalnya "jadwal UTS diumumkan" ke `pengumuman-kampus`. Token perangkat untuk pesan pribadi, misalnya "nilai praktikum Anda sudah keluar" atau "tagihan UKT jatuh tempo", karena topik bisa di-subscribe siapa saja.

**Bagian draf AI yang saya tolak.** Navigasi lewat `navigatorKey.currentContext!` dengan route mentah dari payload. Selain bisa crash saat `route` kosong, payload notifikasi adalah input dari luar dan tidak boleh langsung dipakai sebagai tujuan navigasi.
