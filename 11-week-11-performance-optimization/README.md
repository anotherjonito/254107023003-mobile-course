# Minggu 11 — Optimasi Performa

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#11 Optimasi Performa](https://jti-polinema.github.io/flutter-codelab/11-minggu-11-performance-optimization/index.html) |

## Yang diubah

Pencarian pengumuman tidak lagi mengubah huruf setiap item pada setiap ketukan. `AnnouncementIndex` menyiapkan teks sekali, lalu tiap ketukan hanya memanggil `contains`. Hasilnya dicek sama dengan filter Minggu 9.

Daftar tetap `ListView.separated`. Tidak ada cache gambar karena layar ini tidak memuat gambar dari jaringan.

## Stack

Flutter 3.47.2, Riverpod, GoRouter, Dio, ML Kit (fitur pindai Minggu 10).

## Cara menjalankan

```powershell
cd 11-week-11-performance-optimization
flutter pub get
flutter run
flutter analyze
flutter test
```

## Pengukuran

| 200 pencarian `lab` pada 2.000 item | Waktu |
| --- | --- |
| Filter langsung | 53.605 µs |
| Indeks | 32.007 µs |

Satu pengukuran di mesin ini. Test gagal jika indeks menjadi lebih lambat. Daftar di aplikasi hanya lima baris, jadi angka ini bukan bukti frame rate naik. Detailnya ada di [docs/performance-report.md](docs/performance-report.md).

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Testing

32 test lulus, termasuk kesetaraan indeks dan test waktu. `flutter analyze` bersih.
