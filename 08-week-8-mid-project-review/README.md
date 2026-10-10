# Minggu 8 — Mid Project Review & Code Review

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#08 Mid Project Review](https://jti-polinema.github.io/flutter-codelab/08-minggu-8-mid-project-review-code-review/index.html) |

## Status paruh semester

Campus Notify sudah mencakup login, token aman, refresh 401, daftar dan detail pengumuman, serta struktur feature-first dari Minggu 7. Folder ini adalah salinan kode itu plus satu perbaikan dari review.

Yang belum: Firebase sungguhan, branch `develop`, dan PR yang direview teman. Template PR dan workflow CI sudah ada di `.github/`.

## Fitur dan stack

Sama dengan Minggu 7: Flutter 3.47.2, Riverpod 3.5, GoRouter 18, Dio, flutter_secure_storage, firebase_messaging 16 (belum dikonfigurasi).

## Cara menjalankan

```powershell
cd 08-week-8-mid-project-review
flutter pub get
flutter run
flutter analyze
flutter test
```

## Perbaikan dari review

Daftar pengumuman kosong sebelumnya hanya `ListView` tanpa isi. Sekarang menampilkan "Belum ada pengumuman." Test `empty_announcements_test.dart` mengunci perilaku itu.

![Daftar setelah review](screenshots/hasil-review-daftar.png)

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Peta issue dan PR

| Item | Status |
| --- | --- |
| Template PR (masalah, solusi, cara uji, bukti) | Ada di `.github/pull_request_template.md` |
| CI analyze + test pada pull request | Ada di `.github/workflows/portfolio-check.yml` |
| PR `feature/*` → `develop` yang di-review sejawat | Belum. Butuh branch `develop` dan satu teman reviewer |
| Pesan daftar kosong | Selesai di folder ini, dengan test |

Checklist kesiapan: [docs/review-checklist.md](docs/review-checklist.md).

Prompt review AI, lima temuan, dan keputusan terima/tolak: [docs/ai-review-vs-keputusan.md](docs/ai-review-vs-keputusan.md).

## Testing

21 test lulus (20 warisan Minggu 7 ditambah test daftar kosong). `flutter analyze` bersih.

## Hasil review AI yang saya tolak

AI menyebut domain mengimpor Flutter. Pencarian `package:flutter` di `domain/` dan `core/` kosong, jadi temuan itu saya tolak. AI juga menyarankan access token cukup disimpan di memori. Itu saya tolak karena sesi harus bertahan dan token tidak boleh pindah ke penyimpanan yang tidak terenkripsi.
