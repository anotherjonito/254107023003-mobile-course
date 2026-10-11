# Minggu 4 — Networking & REST API

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#04 Networking & REST API](https://jti-polinema.github.io/flutter-codelab/04-minggu-4-networking-rest-api/index.html) |

## Tujuan

Mengambil data dari REST API (JSONPlaceholder) melalui **Dio → repository → provider Riverpod → UI**, menampilkan empat state (loading, error + retry, empty, success), dan memuat data per halaman dengan infinite scroll.

## Fitur utama

- Dio terpusat (`createDio`): base URL, timeout 10 detik, header `Accept`, `LogInterceptor` hanya di debug. Base URL bisa diganti lewat `--dart-define=API_BASE_URL=...`.
- Model `Post` dan `Comment` dengan `fromJson` aman null **dan** aman tipe (angka berupa string tetap terbaca).
- `PostRepository` (`fetchPosts`, `fetchPostsPage`, `fetchPost`) dan `CommentRepository` sebagai satu-satunya pintu ke API. UI tidak pernah menyentuh Dio.
- `friendlyErrorMessage` di `lib/data/network_errors.dart`: timeout, tanpa koneksi, 401/403, 404, 5xx, format JSON salah.
- Halaman utama **Posts Paged**: 10 item per halaman, prefetch 200 px sebelum ujung, guard request ganda, footer "Semua data termuat.", footer retry jika halaman berikutnya gagal.
- Halaman **Posts API** (tanpa pagination) dengan pull-to-refresh dan tombol muat ulang.
- Detail `/post/:id` (GoRouter): memakai data yang sudah dimuat, atau mengambil dari API bila dibuka langsung. Komentar dimuat dengan state sendiri.
- `tool/mock_server.dart` untuk menguji empty, HTTP 500, dan timeout di emulator.

## Stack

Flutter 3.47.2, Dart 3.13.2, `dio` 5.11.1, `flutter_riverpod` 3.5.0, `go_router` 18.1.5.

## Struktur

```text
lib/
├── main.dart, routes.dart
├── data/
│   ├── api_client.dart          # createDio + API_BASE_URL
│   ├── network_errors.dart      # friendlyErrorMessage
│   ├── providers.dart           # dio, repository, list, detail, komentar
│   ├── paged_posts.dart         # state + notifier pagination
│   ├── models/{post,comment,json_read}.dart
│   └── repositories/{post,comment}_repository.dart
├── pages/{paged_post_page,post_list_page,post_detail_page}.dart
└── widgets/{post_tile,error_view}.dart
test/
├── post_test.dart               # 4 test codelab + edge case
├── comment_test.dart            # AI challenge
├── paged_posts_test.dart        # pagination + guard
├── post_list_page_test.dart     # 4 state UI + navigasi detail
└── support/fakes.dart           # FakePostRepository, helper readPostsOnce
tool/mock_server.dart
docs/ai-log.md
```

## Cara menjalankan

```powershell
cd 04-week-4-networking-rest-api
flutter pub get
flutter run
flutter analyze
flutter test

# uji empty / 500 / timeout dengan server tiruan
dart run tool/mock_server.dart empty     # atau: error, slow
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

## Hasil

| Loading | Success (halaman 1) | Scroll memuat halaman berikut | Semua data termuat |
| --- | --- | --- | --- |
| ![Loading](screenshots/01-loading.png) | ![Success](screenshots/02-success-halaman-1.png) | ![Scroll](screenshots/03-scroll-memuat-halaman.png) | ![Akhir](screenshots/04-semua-data-termuat.png) |

| Detail + komentar | Daftar tanpa pagination | Empty | Error 500 |
| --- | --- | --- | --- |
| ![Detail](screenshots/05-detail-komentar.png) | ![Semua](screenshots/06-daftar-tanpa-paging.png) | ![Empty](screenshots/10-empty-mock-server.png) | ![500](screenshots/11-error-500-mock-server.png) |

| Mode pesawat | Online kembali + Coba lagi | Timeout | URL salah |
| --- | --- | --- | --- |
| ![Pesawat](screenshots/07-error-mode-pesawat.png) | ![Pulih](screenshots/08-pulih-setelah-online.png) | ![Timeout](screenshots/09-error-timeout.png) | ![URL salah](screenshots/12-error-url-salah.png) |

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Uji tiga skenario error (dan tambahan)

| Skenario | Langkah | Hasil |
| --- | --- | --- |
| Internet normal | Jalankan aplikasi | Loading, lalu daftar; scroll sampai 100 post |
| Mode pesawat | `adb shell cmd connectivity airplane-mode enable`, tekan muat ulang | Pesan ramah + Coba lagi; setelah online lagi, Coba lagi memuat daftar |
| URL salah | Base URL ke port lokal tanpa server | "Tidak dapat terhubung ke server…" |
| Timeout | Mock server `slow` (15 detik > timeout 10 detik) | "Koneksi lambat atau timeout…" |
| Empty | Mock server `empty` | "Belum ada data dari server." |
| HTTP 500 | Mock server `error` | "Server bermasalah (500)…" |

## AI Prompt Challenge

Prompt, output awal AI, checklist, dan perbaikan ada di [docs/ai-log.md](docs/ai-log.md). Ringkasnya:

| Temuan pada kode AI | Perbaikan |
| --- | --- |
| Repository membuat Dio sendiri (baseUrl/timeout tersebar) | Dio disuntikkan dari `dioProvider`, konfigurasi hanya di `createDio()` |
| `json['postId'] as int` crash saat field hilang | `readInt`/`readString` aman null dan aman tipe |
| Pesan error tidak lengkap, `e.toString()` mentah ke pengguna | `friendlyErrorMessage` tunggal untuk semua halaman |
| Test hanya happy path | + field hilang, angka string, email null, daftar kosong |

## Refactoring challenge

- [x] Baris post diekstrak menjadi `PostTile`.
- [x] `friendlyErrorMessage` dipindah ke `lib/data/network_errors.dart` dan dipakai halaman paged, non-paged, detail, dan komentar.
- [x] Halaman detail `/post/:id` dengan GoRouter; data diambil dari list yang sudah dimuat atau dari repository bila dibuka langsung (test `postDetailProvider memakai data list yang sudah dimuat`).

## Testing

20 test lulus, `flutter analyze` tanpa issue. Tidak ada request HTTP sungguhan di test; semua memakai `FakePostRepository`/`FakeCommentRepository` lewat override provider.

| File | Isi |
| --- | --- |
| `post_test.dart` | 4 test codelab (fromJson field hilang, connection error, provider sukses, provider error) + angka string + pemetaan timeout/401/404/500/format |
| `comment_test.dart` | `Comment.fromJson` kosong, `postId` string + email null, komentar kosong, detail dari cache list |
| `paged_posts_test.dart` | Halaman pertama, append tanpa menghapus, **guard dua panggilan bersamaan = 1 request**, berhenti saat data habis, error halaman pertama |
| `post_list_page_test.dart` | Widget: loading → success, empty, error + Coba lagi, footer akhir data, tap post → detail + komentar |

## Checklist verifikasi mandiri

- [x] UI tidak memanggil Dio langsung; semua akses data lewat repository + provider.
- [x] Empat state tampil benar: loading, error (+ retry), empty, success.
- [x] Pagination: data bertambah saat scroll, tidak ada request ganda (test guard), ada indikator akhir data.
- [x] `flutter analyze` tanpa issue dan semua test lulus.
- [x] Hasil AI diverifikasi dan didokumentasikan di `docs/`.

## Refleksi

**Mengapa UI dilarang memanggil Dio langsung?** Jika widget memanggil Dio, konfigurasi (baseUrl, timeout, header) tersebar di banyak tempat dan widget tidak bisa diuji tanpa internet. Draf AI untuk komentar sudah menunjukkan contohnya: repository yang membuat Dio sendiri tidak ikut berubah ketika saya mengganti `API_BASE_URL` untuk mock server.

**Pagination client-side vs server.** Client-side cukup jika total data kecil dan sudah diambil sekaligus (seperti 100 post di halaman "Posts API"). Jika data besar atau terus bertambah, pagination server (`_page`/`_limit`) wajib agar payload pertama kecil dan cepat.

**Exception → `AsyncError` tanpa try/catch di widget.** `AsyncNotifier.build()` yang melempar exception otomatis menjadi `AsyncError`, dan widget hanya memetakan `when(error: ...)`. Try/catch eksplisit tetap dibutuhkan ketika state bukan `AsyncValue`, misalnya di `PagedPostsNotifier` yang harus menyimpan item lama sekaligus error.

**Bagian AI yang saya perbaiki.** Dio yang dibuat di dalam repository dan `as int` yang crash saat field hilang. Keduanya lolos `flutter analyze`, jadi hanya bisa ditemukan lewat checklist dan test edge case.
