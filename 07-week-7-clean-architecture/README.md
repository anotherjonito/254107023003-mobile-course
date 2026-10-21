# Minggu 7 — Clean Architecture

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#07 Clean Architecture](https://jti-polinema.github.io/flutter-codelab/07-minggu-7-clean-architecture/index.html) |

## Tujuan

Menata ulang Campus Notify (Minggu 6) menjadi feature-first dengan tiga layer, tanpa mengubah perilaku aplikasi.

```text
presentation (halaman, provider) → domain (entity, kontrak, use case, Failure)
                                 ← data (model, repository impl, Dio, secure storage, FCM)
```

Dependensi hanya mengarah ke dalam: `domain` dan `core` tidak mengimpor Flutter, Dio, sqflite, maupun Firebase.

## Fitur yang dipindahkan

- **auth**: `Login` (use case, berisi validasi), `AuthRepository` + impl, `SessionInspector` terpisah untuk halaman debug token.
- **announcements**: entity `Announcement`, model + `toEntity()`, `GetAnnouncements` (membuang item tanpa id atau judul), detail langsung dari repository.
- **notifications**: `DeviceRepository` (POST/DELETE `/devices`), `PushService` (FCM + notifikasi lokal) yang sama dengan Minggu 6.
- **shared**: `TokenStore`, klien Dio + refresh 401, backend tiruan, pemetaan `DioException` → `Failure`.
- **core**: `Failure`, `Routes` + `routeFromMessage`, `formatDateTime`/`maskToken`.

## Stack

Flutter 3.47.2, Dart 3.13.2, `flutter_riverpod` 3.5.0, `go_router` 18.1.5, `dio` 5.11.1, `flutter_secure_storage` 11.2.0, `firebase_messaging` 16.0.0, `flutter_local_notifications` 23.0.4. Tidak ada package DI tambahan.

## Struktur

```text
lib/
├── main.dart
├── app/router.dart
├── core/{failures,routes,format}.dart
├── shared/{providers.dart, storage/, network/, mock/}
└── features/
    ├── auth/{domain,data,presentation}
    ├── announcements/{domain,data,presentation}
    └── notifications/{domain,data,presentation}
```

## Cara menjalankan

```powershell
cd 07-week-7-clean-architecture
flutter pub get
flutter run
flutter analyze
flutter test
```

Login demo sama seperti Minggu 6: email valid dan kata sandi minimal 6 karakter. FCM sungguhan tetap membutuhkan `google-services.json` dan `--dart-define=ENABLE_FCM=true`.

## Hasil: perilaku sama, struktur berbeda

| Sebelum refactor (Minggu 6) | Sesudah refactor (Minggu 7) |
| --- | --- |
| ![Sebelum](screenshots/sebelum-refactor-daftar.png) | ![Sesudah](screenshots/sesudah-refactor-daftar.png) |

Detail tetap terbuka di `/pengumuman/3`, tanggal sekarang lewat `formatDateTime`:

![Detail sesudah refactor](screenshots/sesudah-refactor-detail.png)

| Grep sebelum (ada temuan) | Grep sesudah (nol) |
| --- | --- |
| ![Sebelum](screenshots/grep-sebelum-refactor.png) | ![Sesudah](screenshots/grep-sesudah-refactor.png) |

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Keputusan arsitektur

- Use case hanya untuk operasi yang punya aturan: `Login` memvalidasi sebelum memanggil server, `GetAnnouncements` membuang item yang tidak bisa dibuka. Detail, logout, dan registrasi perangkat langsung repository → provider.
- Sukses/gagal memakai record Dart, bukan package `Either`.
- Wiring DI hanya di provider. Halaman tidak membuat repository sendiri.
- `SessionInspector` dipisah dari `AuthRepository` karena hanya halaman debug yang membutuhkan operasi token.

Usulan AI, yang saya terima, dan yang saya tolak ada di [docs/usulan.md](docs/usulan.md).

## Testing

20 test lulus, `flutter analyze` tanpa issue.

| File | Isi |
| --- | --- |
| `get_announcements_test.dart` | Use case sukses, failure tanpa melempar, item tidak valid dibuang |
| `login_usecase_test.dart` | Email salah dan kata sandi pendek ditolak tanpa menyentuh repository |
| `core_test.dart` | `routeFromMessage`, format tanggal, `maskToken`, pesan error tidak membocorkan exception |
| `data_layer_test.dart` | Refresh 401 sekali, dua 401 bersamaan, 404 → `NotFoundFailure`, refresh mati → `SessionExpiredFailure` |
| `router_test.dart` | Guard login, daftar → detail → logout, deep link, back ke daftar |

## Refleksi

Interface repository tinggal di domain supaya use case bisa diuji dengan repository palsu tanpa database atau jaringan. Kalau interface ada di data, domain ikut bergantung pada Dio.

Use case untuk setiap operasi satu baris hanya menambah file. Saya pakai use case saat ada aturan yang harus tetap benar walaupun UI berubah, dan repository langsung saat operasinya memang hanya baca atau tulis.

Biaya over-engineering terasa pada jumlah file: satu fitur kecil menjadi enam file. Biayanya sepadan di sini karena aplikasi sudah punya tiga alasan berubah (login, pengumuman, notifikasi) yang sebelumnya tercampur di folder yang sama.
