# Minggu 10 — Integrasi Fitur AI

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#10 Integrasi Fitur AI](https://jti-polinema.github.io/flutter-codelab/10-minggu-10-ai-feature-integration/index.html) |

## Fitur

Tombol pindai di kotak cari menjalankan ML Kit Text Recognition pada gambar `assets/papan.png` (kata "seminar"), lalu memakai kata pertama sebagai kueri pencarian Minggu 9.

Pengenalan berjalan di perangkat. Tidak ada API key dan tidak ada teks yang dikirim ke layanan luar.

## Stack

Flutter 3.47.2, Riverpod, GoRouter, Dio, `google_mlkit_text_recognition` 1.0.3.

## Cara menjalankan

```powershell
cd 10-week-10-ai-feature-integration
flutter pub get
flutter run
flutter analyze
flutter test
```

Masuk dengan email valid dan kata sandi minimal 6 karakter, lalu tekan ikon pindai di kanan kotak cari.

## Hasil

![Hasil pindai mengisi kueri seminar](screenshots/hasil-pindai.png)

## Risiko

| Risiko | Yang saya lakukan |
| --- | --- |
| Teks pribadi terkirim ke cloud | Model ML Kit berjalan di perangkat. Gambar contoh tidak berisi data pribadi. |
| Biaya API | Tidak ada panggilan berbayar. |
| Hasil pindai salah atau kosong | Kueri lama dipertahankan bila hasil kosong. |
| Pengguna mengetik saat pindai berjalan | Ketikan baru tidak ditimpa. Aturannya ada di `query_from_scan.dart`. |

Catatan keputusan: [docs/ai-log.md](docs/ai-log.md).

## Testing

29 test lulus, `flutter analyze` bersih. Tiga test baru memeriksa isi kueri setelah pindai: kotak kosong terisi, ketikan yang berubah tidak ditimpa, hasil kosong diabaikan.

![Analyze dan test](screenshots/verifikasi-analyze-test.png)
