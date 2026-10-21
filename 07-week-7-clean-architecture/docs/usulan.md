# AI Prompt Challenge — Minggu 7

AI saya minta mengusulkan struktur feature-first untuk Campus Notify (kondisi Minggu 6). Keputusan struktur final saya ambil sendiri setelah menilai trade-off-nya.

## 1. Prompt

```text
Project Flutter saya: campus_notify (auth + FCM + daftar pengumuman).
Kondisi kini: folder lib/{data, providers, pages, messaging},
repository tercampur dengan implementasi, widget memanggil Dio langsung.
Tugas:
1. Usulkan struktur feature-first Clean Architecture
   (presentation/domain/data) untuk fitur auth + announcements.
2. Untuk tiap file lama, sebutkan tujuan barunya (pindah/pecah/hapus).
3. Tandai bagian yang over-engineering bila diterapkan ke CRUD sederhana,
   dan kapan use case benar-benar dibutuhkan vs repository langsung.
4. Tunjukkan wiring DI dengan Riverpod (tanpa package DI tambahan).
Jelaskan trade-off setiap keputusan.
```

## 2. Usulan AI vs keputusan saya

| Usulan AI | Keputusan | Alasan |
| --- | --- | --- |
| Satu use case per operasi (`GetAnnouncements`, `GetAnnouncement`, `Login`, `Logout`, `RegisterDevice`, `RefreshSession`) | Sebagian ditolak | `GetAnnouncement`, `Logout`, dan `RegisterDevice` hanya meneruskan ke repository. Use case saya buat hanya bila ada aturan: `Login` (validasi email/kata sandi sebelum menyentuh server) dan `GetAnnouncements` (membuang item tanpa id/judul yang tidak bisa dibuka). Detail pengumuman langsung repository → provider. |
| Package `fpdart` (`Either<Failure, T>`) | Ditolak | Record Dart `({T value, Failure? failure})` sudah cukup dan tidak menambah dependency. Kontraknya sama. |
| `get_it` untuk DI | Ditolak | Riverpod sudah menjadi DI. Wiring ada di `presentation/providers`. |
| Interface repository di domain, implementasi di data | Diterima | `AuthRepository`, `AnnouncementRepository`, `DeviceRepository` di domain; `*Impl` di data. |
| Entity tanpa mapping, `fromJson` hanya di model | Diterima | `Announcement` murni; `AnnouncementModel.toEntity()` satu-satunya tempat parsing JSON. |
| Feature ketiga `notifications` selain auth dan announcements | Diterima, dengan batas | FCM dan registrasi perangkat punya alasan berubah sendiri, jadi saya pisahkan. `SessionInspector` saya pisahkan dari `AuthRepository` agar halaman daftar tidak bergantung pada operasi debug token (interface segregation). |

## 3. Peta file Minggu 6 → Minggu 7

| File Minggu 6 | Tujuan baru |
| --- | --- |
| `data/token_store.dart` | `shared/storage/token_store.dart` (dipakai lintas fitur) |
| `data/auth_repository.dart` | Dipecah: aturan validasi → `features/auth/domain/usecases/login.dart`; token tiruan → `shared/mock/mock_auth_api.dart`; penyimpanan → `features/auth/data/repositories/auth_repository_impl.dart` |
| `data/api_client.dart` | `shared/network/api_client.dart` |
| `data/api_errors.dart` | `core/failures.dart` + `shared/network/dio_failure.dart` |
| `data/announcement_repository.dart` | Dipecah: kontrak domain + `data/repositories/announcement_repository_impl.dart` + `data/models/announcement_model.dart` |
| `data/mock_campus_backend.dart` | `shared/mock/mock_campus_backend.dart` |
| `messaging/push_service.dart` | `features/notifications/data/push_service.dart`; registrasi perangkat lewat `DeviceRepository` |
| `messaging/route_from_message.dart`, `routes.dart` | `core/routes.dart` |
| `pages/*.dart` | `features/*/presentation/pages/` |
| Format tanggal di dalam widget | `core/format.dart` |

## 4. Verifikasi dependency rule

Tiga pencarian di folder hasil refactor (lihat `screenshots/grep-sesudah-refactor.png`):

1. Presentation tidak mengandung `Dio(`, `jsonDecode`, `FlutterSecureStorage`, atau `SharedPreferences` — **nol hasil**.
2. `domain/` dan `core/` tidak mengimpor Flutter, Dio, sqflite, atau Firebase — **nol hasil**.
3. Halaman tidak menginstansiasi `RepositoryImpl`, `TokenStore`, atau `Dio` — **nol hasil**. Wiring hanya ada di provider.

Sebelum refactor, pencarian yang sama pada kode Minggu 6 menemukan `tokenStoreProvider` dan `MockToken` dipanggil langsung dari halaman Notifikasi, serta format tanggal mentah di dalam widget (lihat `screenshots/grep-sebelum-refactor.png`).
