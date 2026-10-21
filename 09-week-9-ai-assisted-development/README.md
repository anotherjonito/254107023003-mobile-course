# Minggu 9 — AI-assisted Development

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#09 AI-assisted Development](https://jti-polinema.github.io/flutter-codelab/09-minggu-9-ai-assisted-development-vibe-coding/index.html) |

## Fitur

Pencarian pengumuman pada Campus Notify. Kotak cari menyaring judul dan isi tanpa memedulikan huruf besar/kecil. Query yang tidak cocok menampilkan empty state, bukan daftar kosong tanpa penjelasan.

Filter ada di `lib/features/announcements/domain/search_announcements.dart`. Halaman tidak memanggil Dio dan tidak memfilter di dalam callback dengan `ref.watch`.

## Stack

Sama dengan Minggu 8, ditambah fungsi filter murni. Flutter 3.47.2, Riverpod, GoRouter, Dio.

## Cara menjalankan

```powershell
cd 09-week-9-ai-assisted-development
flutter pub get
flutter run
flutter analyze
flutter test
```

## Hasil

| Query tidak cocok | Query "lab" (judul dan isi) |
| --- | --- |
| ![Tidak cocok](screenshots/cari-tidak-cocok.png) | ![Lab](screenshots/cari-lab.png) |

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Keputusan terhadap saran AI

Catatan lengkap: [docs/ai-log.md](docs/ai-log.md).

| Saran | Keputusan |
| --- | --- |
| `announcements.searchIgnoreCase(query)` | Ditolak. Method itu tidak ada di `List`. Diganti `filterAnnouncements`. |
| `ref.watch` di dalam `onChanged` | Ditolak. `watch` hanya di `build`. |
| Pencarian juga melihat isi pengumuman | Diterima. Test `cocok di isi, bukan hanya judul`. |
| Paket fuzzy matching | Ditolak. Daftar pendek, dan kecocokan samar membuat kasus "tidak cocok" tidak stabil. |

## Testing

26 test lulus. `flutter analyze` bersih. Empat test filter: huruf besar/kecil, tidak cocok, query spasi, cocok di isi. Satu widget test mengetik query yang tidak ada dan memeriksa kalimat empty state.
