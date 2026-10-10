# Review AI vs keputusan — Minggu 8

Prompt yang saya ajukan pada kode Campus Notify hasil Minggu 7:

```text
Review PR Flutter ini sebagai senior Flutter dev.
Konteks: feature-first Clean Architecture (presentation -> domain <- data),
Riverpod, GoRouter, SQLite + Dio.
Fokus: kebenaran, arsitektur, dan test. Abaikan style.
Berikan 5 temuan teratas + level (blocker/saran)
+ alasan + usulan potongan kode perbaikan.
```

| # | Temuan AI | Level AI | Keputusan | Bukti |
| --- | --- | --- | --- | --- |
| 1 | Daftar pengumuman kosong menampilkan `ListView` blank, pengguna mengira aplikasi macet | Saran | **Diterima dan diperbaiki** | Test `daftar kosong menampilkan pesan, bukan layar blank` gagal sebelum ada teks "Belum ada pengumuman." dan lulus sesudahnya |
| 2 | Domain mengimpor Flutter | Blocker | **Ditolak** | `rg` pada `lib/features/*/domain` dan `lib/core` untuk `package:flutter` tidak menemukan apa pun (screenshot grep Minggu 7) |
| 3 | Tambahkan use case untuk setiap method repository | Saran | **Ditolak** | Detail dan registrasi perangkat tidak punya aturan selain meneruskan data. Use case hanya ada pada `Login` dan `GetAnnouncements` |
| 4 | `Logout` menelan error `push.disable()` | Saran | **Diterima sebagai catatan, tidak diubah** | Kegagalan mencabut token tidak boleh menahan pengguna di dalam aplikasi. Token lokal tetap dihapus |
| 5 | Simpan access token di memori saja supaya lebih cepat | Blocker (saran yang berbahaya) | **Ditolak** | Access token harus tetap di `flutter_secure_storage`. Menyimpannya hanya di memori membuat sesi hilang setiap proses dimatikan, dan saran "lebih mudah di SharedPreferences" melanggar Minggu 6 |

Dua temuan terbukti (1 benar dan diperbaiki, 2 salah dan dibuktikan dengan grep). Satu saran ditolak karena melanggar batas keamanan token.
