# Laporan performa — Minggu 11

Daftar pengumuman di aplikasi hanya lima baris, jadi scroll tidak menghasilkan jank yang bisa dibandingkan. Bottleneck yang nyata ada di pencarian: setiap ketukan memanggil `toLowerCase()` untuk judul dan isi semua item.

## Yang diukur

200 pencarian kata `lab` pada 2.000 pengumuman, di mesin yang sama, lewat `flutter test`:

| Cara | Waktu 200 pencarian |
| --- | --- |
| `filterAnnouncements` (huruf kecil dihitung setiap pencarian) | 53.605 µs |
| `AnnouncementIndex` (huruf kecil dihitung sekali, lalu `String.contains`) | 32.007 µs |

Angka ini satu pengukuran, bukan rata-rata banyak mesin. Test `pengukuran: indeks sekali lalu 200 pencarian vs filter ulang` gagal jika versi indeks menjadi lebih lambat daripada filter langsung.

## Tiga perubahan

1. **Indeks pencarian.** `AnnouncementIndex` menyimpan judul dan isi yang sudah diubah ke huruf kecil. Halaman membuat indeks hanya ketika instance daftar dari provider berubah (`identical`), jadi mengetik tidak menghitung ulang huruf kecil.
2. **Hasil harus sama.** Test membandingkan id hasil indeks dan `filterAnnouncements` untuk `lab`, judul campuran, query kosong, dan query yang tidak cocok.
3. **Daftar tetap lazy.** `ListView.separated` hanya membangun baris yang terlihat. Tidak saya ganti ke `ListView(children: ...)` karena itu membangun semua baris sekaligus.

`RepaintBoundary` dan cache gambar tidak saya tambahkan: layar ini tidak punya gambar jaringan dan tidak ada wilayah yang dilukis ulang terus-menerus.

## Yang tidak disimpulkan

Selisih di atas tidak berarti frame rate aplikasi naik. Lima baris teks tidak membuat frame melewati 16 ms. Indeks baru terasa bila daftar membesar, misalnya arsip pengumuman satu semester.
