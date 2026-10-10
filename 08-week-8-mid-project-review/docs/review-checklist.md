# Review checklist — paruh semester

Project yang direview: Campus Notify hasil Minggu 7 (`08-week-8-mid-project-review`, salinan struktur feature-first).

## Riwayat commit yang ada

Commit yang sudah ada di `main` hanya menyiapkan folder (`Siapkan folder tugas minggu N`), bukan satu perubahan logis per fitur. Pesan itu tidak menyebut fitur, alasan, atau bukti. Contoh penulisan ulang:

| Pesan sekarang | Seharusnya | Alasan |
| --- | --- | --- |
| `Siapkan folder tugas minggu 6` | `feat(auth): login, secure storage, dan refresh 401` | Satu fitur, ada test refresh |
| `Siapkan folder tugas minggu 7` | `refactor(arch): pecah campus notify jadi feature-first` | Memindahkan kode tanpa mengubah perilaku |
| `fix bug` (contoh yang dihindari) | `fix(announcements): tampilkan pesan saat daftar kosong` | Menyebut gejala dan buktinya |

Perbaikan daftar kosong ada di commit kerja minggu ini, dengan test `daftar kosong menampilkan pesan, bukan layar blank`.

## Kesiapan mesin

| Pemeriksaan | Hasil |
| --- | --- |
| `flutter analyze` | Bersih |
| `flutter test` | 21 lulus |
| `dart format` | Tidak ada file yang berubah setelah format |
| CI | `.github/workflows/portfolio-check.yml` menjalankan analyze + test untuk 12 folder pada pull request ke `main` dan `develop` |
| Template PR | `.github/pull_request_template.md` (masalah, solusi, cara uji, bukti, review sejawat) |

## Kesiapan fitur

- [x] Feature-first: auth, announcements, notifications
- [x] Tiga grep sterilitas nol (bukti di folder Minggu 7)
- [x] Login, daftar, detail, logout, dan deep link punya test
- [x] Token tidak tampil penuh
- [ ] FCM dari Firebase Console belum, karena `google-services.json` belum dipasang
- [ ] Belum ada branch `develop` dan belum ada PR yang di-review sejawat. Keduanya butuh akun dan pasangan review, jadi saya siapkan template dan CI-nya dulu.

## Issue yang layak dibuka

1. Pasang Firebase dan buktikan tiga app state dengan pesan dari console.
2. Hapus catatan offline tidak ikut antrean sync (butuh tombstone, dicatat di Minggu 5).
3. Peer review PR kecil untuk pesan daftar kosong.
