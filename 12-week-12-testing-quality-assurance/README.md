# Minggu 12 — Testing & Quality Assurance

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#12 Testing & Quality Assurance](https://jti-polinema.github.io/flutter-codelab/12-minggu-12-testing-quality-assurance/index.html) |

## Yang diuji

Campus Notify yang sama dengan Minggu 11. Tiga lapisan:

| Lapisan | Contoh | File |
| --- | --- | --- |
| Unit | Validasi login, filter pencarian, indeks, route notifikasi, refresh 401 | `test/` |
| Widget | Daftar kosong, query tidak cocok, guard ke halaman login | `test/search_page_test.dart`, `test/router_test.dart` |
| Integrasi | Masuk di emulator, lalu buka "Jadwal kuliah berubah" | `integration_test/app_test.dart` |

Repository palsu dipakai di unit dan widget test supaya tidak ada jaringan. Integrasi memakai backend tiruan di dalam aplikasi, di emulator.

## Stack

Flutter 3.47.2, `flutter_test`, `integration_test` (SDK).

## Cara menjalankan

```powershell
cd 12-week-12-testing-quality-assurance
flutter pub get
flutter analyze
flutter test
flutter test --coverage
flutter test integration_test/app_test.dart -d emulator-5554
```

## Hasil

| Pemeriksaan | Hasil |
| --- | --- |
| `flutter analyze` | Bersih |
| `flutter test` | 32 lulus |
| `flutter test integration_test/app_test.dart -d emulator-5554` | 1 lulus (masuk, buka pengumuman #3) |
| Cakupan baris `lib/` dari `flutter test --coverage` | 390 / 709 (55%) |

Cakupan 55% bukan target yang saya kejar. Bagian yang tidak tersentuh test terutama `PushService` dan halaman debug notifikasi, karena keduanya butuh Firebase yang belum dipasang, serta pemindai ML Kit yang hanya jalan di perangkat. Aturan login, filter, dan router yang dipakai pengguna sudah punya test.

![Daftar setelah masuk](screenshots/daftar-setelah-masuk.png)

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Skenario

1. Pengguna belum masuk dan membuka `/pengumuman/3` langsung. Harapan: halaman login, lalu detail setelah masuk. Widget test `deep link saat logout`.
2. Query `zzz-tak-ada`. Harapan: tidak ada baris, ada kalimat empty state. Unit test dan widget test.
3. Access token kedaluwarsa saat refresh token masih hidup. Harapan: satu kali refresh, request diulang. Test `401 → refresh sekali`.
4. Access dan refresh sama-sama kedaluwarsa. Harapan: token dihapus, pengguna kembali ke login. Test `refresh mati menjadi SessionExpiredFailure`.

## Refleksi

Tanpa test route, payload notifikasi yang berisi URL luar bisa membuka halaman sembarang dan tidak ada yang gagal. Fake repository membuat kasus 401 stabil: tidak tergantung Wi-Fi lab. Widget test cukup untuk empty state. Integrasi baru membuktikan login dan tap berjalan bersama di Android, termasuk plugin secure storage yang tidak ikut di widget test.
