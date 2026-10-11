# AI Prompt Challenge — Minggu 5: memilih storage

AI dipakai untuk membandingkan pilihan storage. Keputusan akhir saya ambil setelah mencoba dan menguji skemanya.

## 1. Prompt

```text
Aplikasi Flutter Offline Notes: CRUD catatan + preferensi tema.
Bandingkan SharedPreferences, Hive, sqflite (SQLite), dan Drift
untuk dua kebutuhan ini. Requirements:
- Kriteria: kompleksitas query, kebutuhan relasi, reaktivitas (stream),
  type-safety, ukuran boilerplate, dan kemudahan testing.
- Beri rekomendasi final: mana untuk preferensi, mana untuk catatan,
  beserta alasannya dalam 1 tabel.
- Tunjukkan skema tabel/kotak untuk 1000+ catatan.
Jelaskan trade-off setiap pilihan.
```

## 2. Output awal AI (dirangkum)

| Kriteria | SharedPreferences | Hive | sqflite | Drift |
| --- | --- | --- | --- | --- |
| Query | Key-value, tanpa filter | Akses per key, filter manual di Dart | SQL penuh: WHERE, ORDER BY, indeks, transaksi | SQL bertipe, query builder |
| Relasi | Tidak ada | Tidak ada join | Foreign key, join | Foreign key, join |
| Reaktivitas | Tidak ada stream | `box.watch()` | Tidak ada, harus muat ulang | `watch()` stream |
| Type-safety | Getter per tipe primitif | Perlu TypeAdapter | Map manual (`fromMap`) | Kelas hasil codegen |
| Boilerplate | Sangat sedikit | Adapter + registrasi | SQL + mapping | Codegen `build_runner` |
| Testing | Mock initial values | Box temporer | DB in-memory (`sqflite_common_ffi`) | DB in-memory |

Rekomendasi AI: **SharedPreferences** untuk tema dan waktu terakhir dibuka; **Drift** untuk catatan "agar daftar real-time lewat stream", dengan alternatif sqflite. Skema yang diusulkan: `notes(id, title, body, updated_at, dirty)` + indeks `updated_at`.

## 3. AI Verification Checklist

| Pertanyaan | Temuan | Keputusan |
| --- | --- | --- |
| Apakah AI menaruh daftar catatan di SharedPreferences? | Tidak. Hanya preferensi kecil. | Diterima. |
| Apakah skema mendukung antrean sync? | Ada `dirty` dan `updated_at`, tetapi indeksnya hanya `updated_at`. Query antrean `WHERE dirty = 1 ORDER BY updated_at` tidak bisa memakai indeks itu secara optimal. | Saya menambahkan indeks gabungan `idx_notes_sync_queue(dirty, updated_at)`. Test 1.000 catatan memeriksa `EXPLAIN QUERY PLAN` memakai indeks ini. |
| Klaim "real-time" didukung stream? | Benar hanya untuk Drift (`watch()`). Dengan sqflite tidak ada stream; UI harus `invalidate` setelah mutasi. | Untuk satu pengguna di satu perangkat, `ref.invalidate(notesProvider)` setelah tambah/edit/hapus sudah cukup. Stream tidak menjadi alasan memilih Drift. |
| Estimasi boilerplate masuk akal? | Drift butuh `drift_dev` + `build_runner` + file `.g.dart`. sqflite cukup `flutter pub add sqflite path` dan satu fungsi `createSchema`. | sqflite lebih ringan untuk dua tabel. |
| Keputusan final | AI merekomendasikan Drift. | **Saya memilih sqflite** (lihat bagian 4). |

## 4. Keputusan final

| Kebutuhan | Pilihan | Alasan |
| --- | --- | --- |
| Tema gelap, waktu terakhir dibuka | `SharedPreferences` | Nilai primitif kecil, dibaca sekali saat start. |
| Catatan (CRUD, dirty, antrean sync) | `sqflite` | Butuh `WHERE dirty = 1`, urut `updated_at`, update bersyarat (`WHERE id = ? AND updated_at = ?`), dan transaksi untuk cache. Semuanya SQL biasa tanpa codegen. |
| Cache posts (bacaan) | Tabel `cached_posts` di database yang sama | Satu file database, ditulis dalam satu transaksi (hapus lama + simpan baru). |
| Ditolak: Hive | Untuk koleksi yang perlu filter + urut + update bersyarat, semua harus ditulis manual di Dart. |
| Ditolak (sementara): Drift | Bagus jika nanti ada banyak tabel/relasi atau butuh stream. Untuk dua tabel, codegen adalah biaya tanpa manfaat yang terasa. |

## 5. Skema akhir

```sql
CREATE TABLE notes(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  body TEXT NOT NULL DEFAULT '',
  updated_at TEXT NOT NULL,      -- ISO-8601, juga dipakai sebagai "versi"
  dirty INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX idx_notes_sync_queue ON notes(dirty, updated_at);

CREATE TABLE cached_posts(
  id INTEGER PRIMARY KEY,
  payload TEXT NOT NULL,         -- JSON post
  cached_at TEXT NOT NULL
);
```

## 6. Aturan konflik

**Last-write-wins berdasarkan `updated_at`.** Di sisi klien aturannya diwujudkan dengan `markSynced`:

```sql
UPDATE notes SET dirty = 0 WHERE id = ? AND updated_at = ?   -- versi yang dikirim
```

Jika catatan diedit saat upload berlangsung, `updated_at` di database sudah berubah sehingga update di atas mengubah 0 baris dan catatan tetap dirty untuk sync berikutnya. Dibuktikan oleh test `markSynced menolak versi lama` dan `catatan diedit saat upload tetap dirty untuk sync berikutnya`.

Batasan yang saya catat: hapus catatan langsung menghapus baris, jadi penghapusan saat offline tidak ikut terkirim ke server. Untuk sinkronisasi dua arah sungguhan dibutuhkan tombstone (`deleted = 1`) atau tabel outbox.

## 7. Hasil testing

`flutter analyze`: No issues found. `flutter test`: 18 test lulus, termasuk repository dengan SQLite in-memory (`sqflite_common_ffi`) dan 1.000 catatan.
