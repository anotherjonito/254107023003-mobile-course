# Minggu 5 — Local Storage & Offline First

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#05 Local Storage & Offline First](https://jti-polinema.github.io/flutter-codelab/05-minggu-5-local-storage-offline-first/index.html) |

## Tujuan

Membangun **Offline Notes**: catatan tetap bisa dibaca, ditambah, diedit, dan dihapus tanpa internet, lalu disinkronkan saat koneksi kembali. Preferensi kecil disimpan di SharedPreferences, catatan dan cache bacaan di SQLite.

## Fitur utama

- **Preferensi** (`PrefsRepository` + SharedPreferences): tema gelap dan waktu terakhir dibuka (dicatat setiap aplikasi start).
- **CRUD catatan** di SQLite (`sqflite`) lewat `NoteRepository`, daftar urut `updated_at` terbaru.
- **Dirty flag + antrean sync**: setiap tambah/edit menandai `dirty = 1`. Tombol sync (dengan badge jumlah) mengirim catatan dirty ke server, lalu menandainya bersih hanya jika versinya belum berubah.
- **Cache-first** untuk posts (endpoint Minggu 4): cache SQLite tampil seketika, refresh berjalan di background, dan saat offline muncul keterangan "Offline — menampilkan cache".
- **Simulasi offline** (saklar di Pengaturan) untuk demo/test yang tidak bergantung Wi-Fi kelas, selain mode pesawat sungguhan.
- `NoteTile` dengan badge "Belum tersinkron", detail `/note/:id` (GoRouter) yang membaca langsung dari repository lokal.

## Stack

Flutter 3.47.2, Dart 3.13.2, `flutter_riverpod` 3.5.0, `go_router` 18.1.5, `shared_preferences`, `sqflite` + `path`, `dio`. Test: `sqflite_common_ffi` (SQLite in-memory di laptop).

## Struktur

```text
lib/
├── main.dart, routes.dart, format.dart
├── data/
│   ├── prefs.dart                    # SharedPreferences
│   ├── providers.dart                # semua provider + notifier
│   ├── sync.dart                     # syncNotes, NotesRemote, PostsCache
│   ├── local/{db,note}.dart          # skema + model
│   └── repositories/note_repository.dart
├── pages/{notes_page,note_detail_page,posts_cache_page,settings_page}.dart
└── widgets/note_tile.dart
test/
├── note_test.dart                    # 4 test codelab
├── note_repository_test.dart         # SQLite in-memory, 1.000 catatan, indeks
├── sync_test.dart                    # online/offline/putus di tengah/edit saat upload
├── widget_test.dart
└── support/memory_db.dart
docs/storage.md                       # AI Challenge + keputusan storage
```

## Cara menjalankan

```powershell
cd 05-week-5-local-storage-offline-first
flutter pub get
flutter run
flutter analyze
flutter test

# mode pesawat di emulator
adb shell cmd connectivity airplane-mode enable    # / disable
```

## Hasil: bukti mode pesawat

| 1. Kosong | 2. Tiga catatan dirty (online) | 3. Mode pesawat + restart: data tetap ada |
| --- | --- | --- |
| ![Kosong](screenshots/01-catatan-kosong.png) | ![Dirty](screenshots/02-tiga-catatan-dirty.png) | ![Restart offline](screenshots/03-mode-pesawat-restart.png) |

| 4. Sync saat offline: gagal, badge tetap 3 | 5. Online lagi: 4 catatan tersinkron, badge 0 | 6. Edit catatan → dirty lagi |
| --- | --- | --- |
| ![Sync gagal](screenshots/04-sync-gagal-offline.png) | ![Sesudah sync](screenshots/05-sesudah-sync-online.png) | ![Detail](screenshots/08-detail-setelah-edit.png) |

Catatan keempat ("Ditulis saat offline") ditambahkan saat mode pesawat masih aktif, lalu ikut terkirim ketika online.

| Posts online (cache diperbarui) | Posts saat offline (dari cache SQLite) | Restart: tema gelap + terakhir dibuka |
| --- | --- | --- |
| ![Posts online](screenshots/06-posts-online-cache-diperbarui.png) | ![Posts offline](screenshots/07-posts-offline-dari-cache.png) | ![Pengaturan](screenshots/09-restart-tema-dan-terakhir-dibuka.png) |

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Aturan konflik

Last-write-wins berdasarkan `updated_at`. Di klien, catatan hanya ditandai bersih dengan `UPDATE ... WHERE id = ? AND updated_at = ?` (versi yang dikirim), sehingga edit yang terjadi selama upload tidak ikut "dianggap terkirim". Detailnya ada di [docs/storage.md](docs/storage.md).

Untuk sinkronisasi, codelab belum punya backend tulis. Catatan dikirim ke `POST /posts` JSONPlaceholder (menjawab 201 tanpa menyimpan) agar mode pesawat benar-benar membuat sync gagal. Yang diuji adalah mekanisme antrean dan dirty flag.

## AI Prompt Challenge

Prompt, tabel perbandingan dari AI, checklist verifikasi, dan keputusan final ada di [docs/storage.md](docs/storage.md).

| Rekomendasi AI | Keputusan saya |
| --- | --- |
| SharedPreferences untuk tema | Diterima |
| Drift untuk catatan karena stream "real-time" | Ditolak → **sqflite**. Stream tidak dibutuhkan untuk satu pengguna; `invalidate` setelah mutasi cukup, tanpa `build_runner` |
| Indeks hanya `updated_at` | Diganti indeks gabungan `(dirty, updated_at)` untuk antrean sync (dibuktikan dengan `EXPLAIN QUERY PLAN`) |
| `markAllSynced` setelah upload | Diganti `markSynced(note)` dengan pengecekan versi |

## Refactoring challenge

- [x] `NoteTile` dengan badge "Belum tersinkron" bila `dirty == true`.
- [x] Logika cache posts dan `syncNotes` dipindah ke `lib/data/sync.dart`; repository tetap fokus CRUD.
- [x] Detail catatan `/note/:id` (GoRouter) membaca dari repository lokal (`noteByIdProvider`), bukan dari state list.

## Testing

18 test lulus, `flutter analyze` tanpa issue.

| File | Isi |
| --- | --- |
| `note_test.dart` | 4 test codelab: `fromMap` field hilang, dirty bertahan, provider sukses/error dengan repository palsu |
| `note_repository_test.dart` | SQLite in-memory: urutan + dirty, update menandai dirty, `markSynced` menolak versi lama, hapus, 1.000 catatan memakai indeks |
| `sync_test.dart` | Online → badge 0, offline → ditolak, koneksi putus di tengah antrean, catatan diedit saat upload tetap dirty |
| `widget_test.dart` | Badge `NoteTile`, alur tambah catatan + validasi judul, waktu buka tercatat saat start, tidak ada snackbar saat start, label aksesibilitas tombol sync |

## Bug yang saya temukan saat uji di emulator

| Bug | Penyebab | Perbaikan + test |
| --- | --- | --- |
| TalkBack membacakan tombol sync hanya sebagai "3" | Teks badge menjadi label semantics dan mengalahkan tooltip di Android | `ExcludeSemantics` pada angka badge; test `tombol sync dibacakan lengkap` |
| Snackbar "Tidak ada yang disinkronkan." muncul saat aplikasi dibuka | `build()` async pada `SyncNotifier` melewati `AsyncLoading`, listener mengira sync selesai | `build()` sinkron; test `membuka halaman tidak memunculkan snackbar sync` |
| "Terakhir dibuka" hanya tercatat saat tab Pengaturan dibuka | `lastOpenedProvider` baru dibaca oleh halaman Pengaturan | Dibaca di `initState` aplikasi; test merah tanpa perbaikan, hijau dengan perbaikan |

## Error umum yang saya alami

- `flutter pub add dio:^5.11.1` di PowerShell menulis `dio: 5.11.1` (tanpa `^`) karena `flutter.bat` memproses tanda `^`. Constraint saya perbaiki manual di `pubspec.yaml`.
- Setelah menambah plugin `shared_preferences`/`sqflite`, aplikasi harus dijalankan ulang penuh (`flutter run`), bukan hot reload.

## Checklist verifikasi mandiri

- [x] UI tidak memanggil SQLite/SharedPreferences langsung; semua lewat repository + provider.
- [x] Aplikasi berfungsi penuh dalam mode pesawat: baca, tambah, edit catatan (screenshot 3–4).
- [x] Badge dirty akurat sebelum/sesudah sync; cache posts tampil tanpa internet.
- [x] `flutter analyze` tanpa issue dan semua test lulus.
- [x] Hasil AI diverifikasi dan didokumentasikan di `docs/`.

## Refleksi

**Mengapa catatan tidak disimpan di SharedPreferences?** SharedPreferences hanya menyimpan nilai primitif. Daftar catatan harus dijadikan satu string JSON besar: setiap edit menulis ulang seluruh daftar, tidak ada query `WHERE dirty = 1`, dan tidak ada update bersyarat untuk aturan konflik. Satu crash saat menulis bisa merusak semua catatan sekaligus.

**Kapan cache-first cukup?** Untuk data bacaan yang jarang berubah dan boleh sedikit basi, seperti daftar posts. Untuk harga, stok, atau saldo, network-first lebih tepat. Cache hanya dipakai sebagai cadangan dengan label jelas bahwa data mungkin kedaluwarsa.

**Dirty flag tanpa memblokir UI.** Menyimpan selalu ke SQLite dulu (cepat, lokal) lalu menandai dirty. Sync berjalan terpisah di `SyncNotifier`, sehingga UI tetap responsif dan hanya badge yang berubah. Tabel outbox menjadi perlu ketika operasi bukan sekadar "versi terbaru catatan", misalnya penghapusan saat offline atau urutan operasi yang harus dipertahankan.

**Rekomendasi AI yang saya tolak.** Drift untuk catatan. Argumen "real-time lewat stream" benar secara teknis, tetapi tidak dibutuhkan aplikasi ini, sementara biayanya (`build_runner`, file generated) nyata. Saya juga mengganti indeks usulan AI karena tidak cocok dengan query antrean yang sebenarnya dijalankan.
