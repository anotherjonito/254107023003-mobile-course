# Minggu 1 — Mobile Development Ecosystem & Flutter Refresh

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#01 Mobile Development Ecosystem](https://jti-polinema.github.io/flutter-codelab/01-minggu-1-mobile-development-ecosystem-flutter-refresh/index.html) |

## Yang dibuat

Aplikasi profil satu layar. `lib/main.dart` menampilkan nama, NIM, dan mata kuliah Pemrograman Mobile. Ikon dan teks memakai widget dasar (`Scaffold`, `Column`, `Icon`, `Text`).

## Cara menjalankan

```powershell
cd 01-week-1-mobile-development-ecosystem-flutter-refresh
flutter pub get
flutter run
flutter analyze
flutter test
```

## Hasil

![Profil di emulator](screenshots/profile_app.png)

## Lingkungan

Flutter 3.47.2 stable, Dart 3.13.2. Emulator yang dipakai: Pixel 10 Pro (`emulator-5554`), Android 17. `flutter doctor` masih mengingatkan lisensi Android yang belum saya setujui dan Visual Studio C++ yang tidak terpasang. Keduanya tidak menghalangi build Android.

Hot reload (`r`) memakai ulang state yang masih ada. Hot restart (`R`) menjalankan `main` dari awal, jadi state hilang. Untuk layar stateless ini keduanya sama-sama langsung menampilkan profil.

## Checklist

- [x] Aplikasi berjalan di emulator dan UI bawaan diganti profil.
- [x] Nama, NIM, dan satu informasi tambahan (mata kuliah) tampil.
- [x] `flutter analyze` dan widget test judul profil.
- [ ] Lisensi Android SDK belum saya setujui lewat `flutter doctor --android-licenses`.
