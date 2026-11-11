# Pemrograman Mobile — Joni Yoga Kusuma

254107023003 · TI-3F · [anotherjonito](https://github.com/anotherjonito)

Jobsheet: [jti-polinema.github.io/flutter-codelab](https://jti-polinema.github.io/flutter-codelab/)

Flutter 3.47.2, Dart 3.13.2, emulator Pixel 10 Pro (`emulator-5554`, Android 17).

## Isi

| Minggu | Folder | Yang ada |
| --- | --- | --- |
| 1 | [Profil](01-week-1-mobile-development-ecosystem-flutter-refresh/README.md) | Satu layar: nama, NIM, mata kuliah |
| 2 | [Academic Overview](02-week-2-declarative-ui-responsive-design/README.md) | Dashboard 1 kolom / 2 kolom, tema, 9 widget test |
| 3 | [ToDo + GoRouter](03-week-3-navigation-state-management/README.md) | Daftar, filter, detail, statistik loading/error/success, deep link |
| 4 | [REST](04-week-4-networking-rest-api/README.md) | JSONPlaceholder, empat state, pagination, komentar |
| 5 | [Offline Notes](05-week-5-local-storage-offline-first/README.md) | SQLite, SharedPreferences, dirty flag, cache posts |
| 6 | [Campus Notify](06-week-6-authentication-security-fcm/README.md) | Login, secure storage, refresh 401, notifikasi 3 state |
| 7 | [Clean Architecture](07-week-7-clean-architecture/README.md) | Feature-first auth, announcements, notifications |
| 8 | [Review](08-week-8-mid-project-review/README.md) | Checklist, CI, perbaikan daftar kosong |
| 9 | [Pencarian](09-week-9-ai-assisted-development/README.md) | Filter judul dan isi + empty state |
| 10 | [Pindai teks](10-week-10-ai-feature-integration/README.md) | ML Kit di perangkat, hasil masuk ke kotak cari |
| 11 | [Performa](11-week-11-performance-optimization/README.md) | Indeks pencarian, diukur pada 2.000 item |
| 12 | [Testing](12-week-12-testing-quality-assurance/README.md) | 32 unit/widget test, 1 integration test, cakupan 55% |

## Menjalankan

Dari folder minggu yang dipilih:

```powershell
flutter pub get
flutter run -d emulator-5554
flutter analyze
flutter test
```

Minggu 12 juga:

```powershell
flutter test integration_test/app_test.dart -d emulator-5554
```

Login demo Minggu 6–12: email apa pun yang valid, kata sandi minimal 6 karakter. Backend pengumuman berjalan di memori, bukan server kampus.

## Yang belum

- Lisensi Android SDK belum saya setujui (`flutter doctor --android-licenses`).
- `google-services.json` belum ada, jadi token FCM sungguhan dan kampanye Firebase Console belum terbukti. Izin notifikasi, banner lokal, dan klik dari foreground, background, serta terminated sudah dicoba di Minggu 6.
- Belum ada branch `develop` dan belum ada pull request yang direview teman. Template dan workflow CI ada di `.github/`.
