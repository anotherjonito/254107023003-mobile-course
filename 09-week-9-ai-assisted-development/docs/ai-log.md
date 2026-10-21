# Catatan pemakaian AI — Minggu 9

Fitur yang ditambah: pencarian judul dan isi pengumuman, plus empty state bila tidak ada yang cocok.

## Prompt

```text
Peran: senior Flutter dev
Konteks: feature-first, presentation bergantung ke domain, domain tidak mengimpor Flutter
Tugas: tambah search judul dan isi pengumuman + empty state
Batas: jangan ubah arsitektur, jangan panggil Dio dari widget, maks 80 baris
Output: fungsi filter + 3 test (huruf besar/kecil, tidak cocok, query kosong)
```

## Output awal yang saya tolak

Draf pertama memakai method yang tidak ada:

```dart
final result = announcements.searchIgnoreCase(query);
```

`List` tidak punya `searchIgnoreCase`. Saya cek dengan autocomplete dan dengan mencari nama itu di SDK; tidak ada. Klaim "method bawaan Dart" itu salah.

Draf yang sama juga meletakkan `toLowerCase()` di dalam `build` dan menyaring lewat `ref.watch` di callback `onChanged`. `onChanged` bukan tempat `ref.watch`.

## Yang saya pakai

`filterAnnouncements` di `features/announcements/domain/search_announcements.dart`. Fungsi itu murni: query dipangkas, perbandingan tidak memedulikan huruf besar/kecil, query kosong mengembalikan daftar asli. Halaman hanya menyimpan teks dan memanggil fungsi itu.

## Yang saya terima dari review kedua

Review susulan bilang pencarian harus mencakup isi, bukan hanya judul, karena pengguna mengetik "lab" untuk mencari tempat praktikum. Itu benar untuk data pengumuman ini, dan saya tambahkan. Test `cocok di isi, bukan hanya judul` menguncinya.

## Yang saya tolak dari review kedua

Review yang sama menyarankan paket `fuzzywuzzy` untuk typo. Paket itu tidak saya pakai: daftar pengumuman pendek, ketergantungan baru tidak sebanding, dan kecocokan samar membuat test "tidak cocok" menjadi tidak stabil.

## Bukti

`flutter analyze` bersih. `flutter test` 26 lulus, termasuk empat test filter dan satu widget test empty state.
