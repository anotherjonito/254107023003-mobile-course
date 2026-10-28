# Catatan fitur AI — Minggu 10

Fitur: tombol "Pindai papan" membaca `assets/papan.png` dengan ML Kit Text Recognition, lalu mengisi kotak cari.

Gambar contoh hanya berisi kata "seminar". Tidak ada data pribadi, tidak ada API key, dan tidak ada permintaan ke layanan cloud.

## Prompt yang saya pakai untuk meninjau desain

```text
Tombol pindai mengisi kotak cari. Bagaimana jika pengguna mengetik
selagi pengenalan teks masih berjalan?
```

Saran yang masuk: timpa saja dengan hasil terbaru. Saya tolak. `queryFromRecognizedText` mempertahankan ketikan jika isinya sudah berubah sejak pemindaian dimulai, dan tidak mengosongkan kotak bila hasil pindai kosong. Tiga unit test mengunci ketiga kasus itu.

## Hasil di emulator

ML Kit membaca papan contoh sebagai "seminar". Daftar tersaring menjadi "Seminar keamanan aplikasi mobile".
