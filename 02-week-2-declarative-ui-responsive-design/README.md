# Minggu 2 — Declarative UI & Responsive Design

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#02 Declarative UI & Responsive Design](https://jti-polinema.github.io/flutter-codelab/02-minggu-2-declarative-ui-responsive-design/index.html) |

## Tujuan

Membangun halaman **Academic Overview** yang deklaratif dan responsif: satu kolom di layar sempit, dua kolom di layar lebar, memiliki tema terang/gelap yang bisa diganti manual, dan tetap terbaca oleh screen reader.

## Fitur utama

- Header profil (`Container` + `Row` + `Column` + `Expanded`) berisi nama, NIM, kelas, dan mata kuliah.
- Enam kartu informasi memakai widget reusable `InfoCard` (judul, nilai, ikon, keterangan).
- `LayoutBuilder` dengan satu konstanta `kWideBreakpoint = 700`: lebar < 700 → 1 kolom, ≥ 700 → 2 kolom.
- Toggle tema memakai `CupertinoSwitch` di `AppBar`; state disimpan di `DashboardApp` (`StatefulWidget`) dan diturunkan lewat callback.
- Tema awal mengikuti tema sistem, warna diambil dari `Theme.of(context).colorScheme` sehingga otomatis menyesuaikan mode gelap.
- `Semantics` pada header profil, setiap kartu, judul bagian, dan switch tema (label "Mode gelap").
- Halaman warm-up "Kartu profil" (ikon kartu di AppBar) berisi latihan `ProfileCard`.

## Stack

Flutter 3.47.2 (Dart 3.13.2), Material 3, Cupertino widgets, `flutter_test`.

## Struktur

```text
lib/
├── main.dart                    # DashboardApp (StatefulWidget) + tema
├── breakpoints.dart             # kWideBreakpoint, kMaxContentWidth
├── overview_data.dart           # data profil dan kartu
├── academic_overview_page.dart  # halaman utama + ThemeToggle
├── warmup/profile_card.dart     # latihan warm-up
└── widgets/
    ├── info_card.dart
    ├── info_grid.dart           # menyusun kartu per baris (Row + Expanded)
    └── profile_header.dart
test/
├── widget_test.dart             # responsif, tema, aksesibilitas
└── expanded_experiment_test.dart# eksperimen Expanded/overflow
```

## Cara menjalankan

```powershell
cd 02-week-2-declarative-ui-responsive-design
flutter pub get
flutter run            # pilih emulator / perangkat
flutter analyze
flutter test
```

Untuk melihat dua kolom di ponsel, putar emulator ke landscape (lebar Pixel 10 Pro ±952 dp).

## Hasil

| Layar sempit (1 kolom, terang) | Layar sempit (1 kolom, gelap) | Warm-up kartu profil |
| --- | --- | --- |
| ![Narrow light](screenshots/narrow-light.png) | ![Narrow dark](screenshots/narrow-dark.png) | ![Warm-up](screenshots/warmup-profile-card.png) |

Layar lebar (landscape, 2 kolom), gelap dan terang:

![Wide dark](screenshots/wide-dark.png)

![Wide light](screenshots/wide-light.png)

Verifikasi `flutter analyze` dan `flutter test`:

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Eksperimen warm-up dan layout

| Eksperimen | Yang saya amati |
| --- | --- |
| Menghapus `Expanded` pada baris nama | Nama panjang keluar dari kartu dan muncul garis kuning-hitam "RenderFlex overflowed". Saya jadikan test `Warm-up: tanpa Expanded...` agar bisa diulang. |
| `mainAxisSize.min` → default (`max`) | Kartu memanjang setinggi layar karena `Column` mengambil semua ruang vertikal yang tersedia. |
| Menambah baris data | Baris "Matkul" memakai pola `Row` + `Expanded` yang sama dengan NIM dan Kelas. |
| Breakpoint 700 diganti 500 | Di portrait (±427 dp) tetap 1 kolom, tetapi di landscape kecil langsung 2 kolom dan kartu menjadi sempit. Saya kembalikan ke 700. |
| `themeMode: ThemeMode.dark` | Seluruh warna kartu dan header ikut gelap karena diambil dari `colorScheme`, bukan warna hardcode. |
| Ukuran layar berbeda | Portrait 1 kolom, landscape 2 kolom (lihat screenshot). |
| `Semantics` | Kartu dibacakan sebagai satu kalimat, misalnya "Kehadiran: 92%. Batas minimal 80%". |

## AI Prompt Challenge

Setelah dashboard berjalan, AI dipakai untuk membandingkan alternatif tata letak, lalu setiap sarannya saya uji.

**Prompt 1 — desain**

```text
Bandingkan dua tata letak dashboard akademik untuk Flutter: versi GridView dan
versi LayoutBuilder + Column. Jelaskan trade-off responsif dan aksesibilitasnya.
```

Ringkasan jawaban AI:

- `GridView.count` ringkas dan lazy, tetapi `childAspectRatio` membuat tinggi sel tetap. Saat ukuran teks sistem diperbesar, isi kartu bisa terpotong/overflow.
- `LayoutBuilder` + `Column`/`Row` + `Expanded` membuat tinggi kartu mengikuti isi sehingga lebih aman untuk teks besar, tetapi tidak lazy (tidak masalah untuk 4–10 kartu).
- Untuk daftar panjang, pakai `GridView.builder` dengan `SliverGridDelegateWithMaxCrossAxisExtent`.

**Prompt 2 — penguatan konsep**

```text
Jelaskan kapan penggunaan Expanded justru menyebabkan overflow di dalam Row,
beri contoh kode yang gagal dan perbaikannya.
```

Ringkasan jawaban AI: `Expanded` di dalam `Row` yang lebarnya tidak terbatas (misalnya di dalam `SingleChildScrollView` horizontal) memicu error "RenderFlex children have non-zero flex but incoming width constraints are unbounded". Overflow juga tetap terjadi jika anak berukuran tetap di sebelah `Expanded` sudah lebih lebar dari `Row`. Perbaikannya: beri batas lebar (`SizedBox`/`ConstrainedBox`), atau hapus scroll horizontal.

**Prompt 3 — verifikasi**

```text
Periksa kembali rekomendasi layout di atas: apakah tetap responsif di bawah 600px,
apakah mengurangi aksesibilitas, dan apakah ada widget yang tidak tersedia di
Flutter stabil saat ini?
```

Ringkasan jawaban AI: kedua versi tetap 1 kolom di bawah 600 px selama breakpoint ≥ 600; versi `GridView` dengan rasio tetap berisiko untuk teks besar; semua widget yang disebut (`LayoutBuilder`, `GridView.count`, `SliverGridDelegateWithMaxCrossAxisExtent`, `MediaQuery.sizeOf`) ada di Flutter stable.

**Keputusan dan verifikasi saya**

| Saran AI | Keputusan | Alasan dan bukti |
| --- | --- | --- |
| Pakai `LayoutBuilder` + `Row`/`Expanded` per baris | Diterima (`InfoGrid`) | Tinggi kartu mengikuti isi. Test "Teks diperbesar 200% tidak membuat layout overflow" lulus. |
| `GridView.count` dengan `childAspectRatio: 2.6` dari codelab | Tidak dipakai | Rasio tetap berisiko terpotong ketika teks diperbesar; kartu hanya 6 sehingga lazy loading tidak diperlukan. |
| `Expanded` di Row tanpa batas lebar akan error | Benar | Dibuktikan oleh test `Expanded di Row dalam scroll horizontal gagal`. |
| Breakpoint 600 | Ditolak, tetap 700 | Ketentuan tugas menyebut 700; pada 600–699 dp kartu dua kolom masih terlalu sempit untuk nilai seperti "2/16". |
| Widget yang disebut ada di Flutter stable | Benar | `flutter analyze` bersih dengan Flutter 3.47.2. |

## Refactoring challenge

- [x] Kartu diekstrak menjadi `InfoCard` yang menerima data (`OverviewItem`), tidak ada duplikasi widget.
- [x] Warna memakai `Theme.of(context).colorScheme` dan `textTheme`, tidak ada warna hardcode di kartu/header.
- [x] Breakpoint hanya didefinisikan sekali di `lib/breakpoints.dart`.
- [x] `flutter analyze` tanpa error/warning.

## Testing

| Test | Yang diperiksa |
| --- | --- |
| Dashboard satu kolom di layar sempit | Lebar 400: kartu ke-2 berada di bawah kartu ke-1, lebar kartu < 700 |
| Dashboard dua kolom di layar lebar | Lebar 1200: kartu ke-1 dan ke-2 sejajar, lebar kartu > 500 |
| Breakpoint 700 px | Lebar 699 → 1 kolom, 700 → 2 kolom (nilai batas) |
| CupertinoSwitch mengganti tema | Brightness berubah light → dark dan ikon berubah |
| Teks diperbesar 200% | Tidak ada exception overflow |
| Label aksesibilitas | Label kartu, profil, dan "Mode gelap" ditemukan screen reader |
| 3 test eksperimen `Expanded` | Overflow tanpa `Expanded`, aman dengan `Expanded`, error di lebar tak terbatas |

Hasil: **9 test lulus**, `flutter analyze` tanpa issue.

## Checklist verifikasi

- [x] `flutter analyze` tidak menghasilkan error.
- [x] `flutter test` lulus semua widget test responsif.
- [x] Aplikasi berjalan di layar sempit (portrait) dan lebar (landscape) pada emulator Pixel 10 Pro.
- [x] Dark mode memiliki kontras dan teks yang terbaca (screenshot gelap).
- [x] Struktur widget dapat dijelaskan (lihat bagian Struktur).
- [x] Screenshot, folder `test/`, dan README tersimpan di folder Week 2.

## Refleksi

**Imperative vs declarative.** Pada cara imperatif saya harus memberi perintah satu per satu: "ubah teks label ini, sembunyikan tombol itu". Di Flutter saya cukup menulis bagaimana tampilan untuk state tertentu. Saat `isDark` berubah, saya hanya memanggil `setState` dan seluruh tema dibangun ulang dari nilai baru, tanpa mengubah widget satu per satu.

**Kapan `Expanded` membantu dan kapan error.** `Expanded` membantu ketika anak `Row`/`Column` harus mengisi sisa ruang, misalnya kolom teks di sebelah avatar. Ia justru error ketika parent tidak memberi batas (scroll horizontal), dan tidak menyelamatkan layout jika elemen berukuran tetap di sebelahnya sudah melebihi lebar layar.

**Breakpoint dan tema.** Breakpoint menentukan apakah informasi terasa lega atau sesak. Dua kolom di 500 dp membuat nilai kartu sempit, sehingga saya memilih 700. Tema yang memakai `colorScheme` membuat mode gelap tetap kontras tanpa menulis dua set warna.

**Verifikasi saran AI.** Saya tidak langsung percaya klaim "lebih aksesibel". Klaimnya saya ubah menjadi test (teks 200%, test `Expanded`), lalu memeriksa `flutter analyze` untuk memastikan semua widget yang disebut ada di Flutter stable.
