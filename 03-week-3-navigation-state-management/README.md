# Minggu 3 — Navigation & State Management

| | |
| --- | --- |
| Nama | Joni Yoga Kusuma |
| NIM | 254107023003 |
| Kelas | TI-3F |
| Codelab | [#03 Navigation & State Management](https://jti-polinema.github.io/flutter-codelab/03-minggu-3-navigation-state-management/index.html) |

## Tujuan

Membangun aplikasi ToDo dua halaman dengan **GoRouter** dan **Riverpod**: daftar tugas yang statenya bertahan saat berpindah halaman, halaman detail yang bisa dibuka langsung lewat path, dan halaman statistik asinkron yang menangani loading, error, dan success dengan `AsyncValue`.

## Fitur utama

- `MaterialApp.router` + `StatefulShellRoute` dengan `NavigationBar` (tab ToDo dan Statistik).
- Rute: `/` (daftar), `/todo/:id` (detail, nested di bawah `/`), `/stats` (statistik), plus halaman error untuk path tak dikenal.
- `TodoListNotifier` (`Notifier<List<Todo>>`): tambah, centang, hapus, selalu membuat list baru (immutable).
- Provider turunan `filteredTodosProvider` untuk filter Semua/Aktif/Selesai dan `todoByIdProvider` (family) untuk detail.
- `TodoTile` sebagai widget baris terpisah.
- `StatsNotifier` (`AsyncNotifier`): delay 2 detik, peluang gagal 30%, data dihitung dari ToDo. UI menangani loading, error + "Coba lagi", success, dan refresh yang tetap menampilkan data lama.
- Saklar "Simulasi server gagal" untuk mendemokan state error kapan saja.
- Deep link Android `todo://week3/<path>` untuk membuka path secara langsung.

## Stack

Flutter 3.47.2, Dart 3.13.2, `flutter_riverpod` 3.5.0, `go_router` 18.1.5.

## Struktur

```text
lib/
├── main.dart                 # ProviderScope + MaterialApp.router
├── routes.dart               # konstanta rute + createRouter()
├── models/todo.dart          # Todo, TodoFilter, TodoStats
├── providers/
│   ├── todo_provider.dart    # Notifier ToDo, filter, todoById
│   └── stats_provider.dart   # StatsSimulator + AsyncNotifier statistik
├── pages/
│   ├── shell_page.dart       # Scaffold + NavigationBar
│   ├── todo_page.dart
│   ├── todo_detail_page.dart
│   └── stats_page.dart
└── widgets/todo_tile.dart
test/
├── widget_test.dart          # test codelab + filter/hapus
├── todo_notifier_test.dart   # unit test notifier & provider turunan
├── stats_notifier_test.dart  # AsyncValue: error, batas 30%, retry, refresh
└── router_test.dart          # navigasi, deep link, NavigationBar
docs/ai-log.md                # AI Prompt Challenge
```

## Cara menjalankan

```powershell
cd 03-week-3-navigation-state-management
flutter pub get
flutter run
flutter analyze
flutter test

# deep link saat aplikasi terpasang di emulator
adb shell am start -a android.intent.action.VIEW -d "todo://week3/todo/3" com.example.week3_navigation
```

## Hasil

| Kosong | Daftar + centang | Filter Aktif |
| --- | --- | --- |
| ![Kosong](screenshots/01-todo-kosong.png) | ![Daftar](screenshots/02-todo-list.png) | ![Filter](screenshots/03-filter-aktif.png) |

| Detail `/todo/2` | Deep link `todo://week3/todo/3` |
| --- | --- |
| ![Detail](screenshots/04-detail-todo.png) | ![Deep link](screenshots/09-deep-link-todo-3.png) |

| Loading | Error (gagal acak 30%) | Success | Refresh (data lama tetap tampil) |
| --- | --- | --- | --- |
| ![Loading](screenshots/05-stats-loading.png) | ![Error](screenshots/06-stats-error.png) | ![Success](screenshots/07-stats-success.png) | ![Refresh](screenshots/08-stats-refresh-data-lama.png) |

State error pada screenshot terjadi alami dari peluang gagal 30% saat pertama kali tab Statistik dibuka; setelah "Coba lagi" data berhasil dimuat.

![Analyze dan test](screenshots/verifikasi-analyze-test.png)

## Praktikum 3 — uji ketiga state

1. Membuka tab Statistik: spinner + "Memuat statistik…" tampil sekitar 2 detik.
2. Error: selain menunggu peluang 30%, saya memakai saklar "Simulasi server gagal" (pengganti `throw Exception(...)` sementara di `build()`). UI menampilkan pesan dan tombol **Coba lagi**.
3. **Coba lagi** memanggil `ref.invalidate(statsProvider)` sehingga `build()` dijalankan ulang; setelah saklar dimatikan, data tampil.
4. Refresh dari state success tidak mengosongkan layar. Data lama tetap tampil dengan indikator tipis di atas.

## AI Prompt Challenge

Prompt, output awal AI, temuan checklist, dan perbaikan ada di [docs/ai-log.md](docs/ai-log.md). Ringkasnya:

| Temuan pada kode AI | Perbaikan |
| --- | --- |
| Error tidak pernah tampil karena retry otomatis Riverpod 3 | `retry: (retryCount, error) => null` + test bukti |
| `Random()` dan delay di dalam `build` sehingga test flaky | `StatsSimulator` disuntikkan, test memakai `FixedRandom` |
| `retry()` manual menghapus data lama | `ref.invalidate` (data lama tetap ada saat reload) |
| Data statistik hardcode | Dihitung dari `todoListProvider` |
| `ProviderContainer()` tanpa dispose | `ProviderContainer.test()` |

## Refactoring challenge

- [x] Baris ToDo dipisah menjadi `TodoTile`.
- [x] Filter diekstrak menjadi provider turunan `filteredTodosProvider`.
- [x] ToDo terintegrasi dengan GoRouter: `/` daftar, `/stats` statistik, `NavigationBar` untuk berpindah.

## Testing

18 test lulus, `flutter analyze` tanpa issue.

| File | Isi |
| --- | --- |
| `widget_test.dart` | Test resmi codelab "menambah tugas baru", judul kosong ditolak, centang + filter + hapus |
| `todo_notifier_test.dart` | add/trim, tolak kosong, toggle immutable, remove, filter turunan, `TodoStats` |
| `stats_notifier_test.dart` | Batas 30% (0.29 gagal, 0.30 sukses), retry, saklar gagal, widget loading → error → data → refresh |
| `router_test.dart` | Buka detail lalu back, deep link `/todo/42`, NavigationBar + state bertahan, path tak dikenal |

Catatan: test codelab asli memakai `tester.pump()` setelah menekan Tambah. Di aplikasi saya test ini gagal karena dialog masih beranimasi keluar, sehingga `TextField` berisi teks yang sama ikut ditemukan (2 widget). Saya ganti dengan `pumpAndSettle()` dan menuliskan alasannya di komentar test.

## Checklist verifikasi mandiri

- [x] Navigasi GoRouter bekerja: pindah halaman, back, dan akses path detail langsung (test + deep link).
- [x] `ProviderScope` membungkus root; state ToDo bertahan saat berpindah tab (test `NavigationBar pindah ke /stats...`).
- [x] UI `AsyncValue` menangani loading, error, dan success.
- [x] `flutter analyze` tanpa issue dan semua test lulus.
- [x] Hasil AI diverifikasi dan didokumentasikan di `docs/`.

## Refleksi

**Kapan `setState` cukup?** Untuk state yang hanya dipakai satu widget, misalnya isi `TextField` di dialog tambah tugas (`_AddTodoDialog` tetap `StatefulWidget`). Daftar ToDo dipakai halaman daftar, detail, dan statistik, jadi state itu dinaikkan ke Riverpod.

**`context.go` vs `context.push`.** `go` mengganti lokasi dan membangun stack dari struktur rute. Karena `/todo/:id` nested di bawah `/`, tombol back tetap kembali ke daftar. `push` menumpuk halaman di atas stack yang ada, cocok untuk halaman sementara yang tidak perlu punya URL bermakna. Untuk deep link saya memakai `go` agar path yang dibuka langsung tetap punya halaman induk.

**`AsyncValue` vs tiga boolean.** Dengan `isLoading`, `hasError`, dan `data` terpisah, mudah lupa mereset salah satu sehingga spinner dan pesan error tampil bersamaan. `AsyncValue` adalah satu nilai dengan satu keadaan yang jelas, dan `AsyncValue.guard`/`AsyncNotifier` otomatis mengubah exception menjadi `AsyncError`.

**Bagian AI yang saya perbaiki.** Yang paling penting adalah retry otomatis Riverpod 3. Kodenya terlihat benar dan analyze bersih, tetapi state error tidak pernah muncul. Ini baru ketahuan setelah ditest, bukan saat dibaca.
