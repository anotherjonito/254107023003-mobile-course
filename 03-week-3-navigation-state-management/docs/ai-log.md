# AI Prompt Challenge — Minggu 3

Sesuai bagian AI Challenge, AI dipakai untuk membuat boilerplate `StatsPage`, lalu hasilnya saya periksa dengan checklist verifikasi dan test.

## 1. Prompt

```text
Buatkan halaman Flutter bernama StatsPage menggunakan flutter_riverpod.
Requirements:
- ConsumerWidget dengan satu AsyncNotifierProvider yang mensimulasikan
  pengambilan data statistik (delay 2 detik, kadang gagal 30%).
- UI harus menangani loading (spinner), error (pesan + tombol retry),
  dan success (ListView 3 item).
- Berikan unit test untuk notifier-nya.
Jelaskan setiap bagian kode dalam komentar.
```

## 2. Output awal AI (dipersingkat)

```dart
class StatsNotifier extends AsyncNotifier<List<String>> {
  @override
  Future<List<String>> build() async {
    // Simulasi network delay 2 detik
    await Future.delayed(const Duration(seconds: 2));
    // 30% kemungkinan gagal
    if (Random().nextInt(10) < 3) {
      throw Exception('Gagal mengambil statistik');
    }
    return ['Total: 10', 'Selesai: 4', 'Tersisa: 6'];
  }

  // Dipanggil dari tombol retry
  Future<void> retry() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(build);
  }
}

final statsProvider =
    AsyncNotifierProvider<StatsNotifier, List<String>>(StatsNotifier.new);

class StatsPage extends ConsumerWidget {
  // ... ref.watch(statsProvider).when(
  //   loading: spinner,
  //   error: (e, st) => Text('Error: $e') + ElevatedButton(retry),
  //   data: ListView.builder 3 item)
}

void main() {
  test('stats notifier returns 3 items', () async {
    final container = ProviderContainer();
    final result = await container.read(statsProvider.future);
    expect(result.length, 3);
  });
}
```

## 3. Hasil AI Verification Checklist

| Pertanyaan checklist | Temuan pada draf AI | Tindakan saya |
| --- | --- | --- |
| State diubah secara immutable? | Ya, tidak ada `state.add()`. | Dipertahankan. Di `TodoListNotifier` saya juga selalu membuat list baru, dibuktikan test `toggle membuat list baru (immutable)`. |
| `ref.watch` hanya di `build`, `ref.read` di callback? | Ya. | Dipertahankan. |
| Ketiga state AsyncValue ditangani? | Ditangani di UI, **tetapi tidak pernah tampil sebagai error**. Riverpod 3 mencoba ulang provider yang gagal secara otomatis, sehingga state tetap `AsyncLoading` dan spinner berputar terus. | Menambahkan `retry: (retryCount, error) => null`. Bukti: probe test tanpa opsi ini menghasilkan `TimeoutException` setelah 3 detik dengan state `AsyncLoading<int>(error: ...)`. Dengan opsi ini, test `nilai acak 0.29 (< 30%) menghasilkan error` lulus. |
| Provider bertipe eksplisit, tidak duplikat? | Ya. | Dipertahankan. |
| API Riverpod lama (`StateProvider`, `StateNotifierProvider`)? | Tidak dipakai. | Saya juga memakai `Notifier` untuk filter (bukan `StateProvider`). |
| `flutter analyze` / `flutter test` lolos? | Test AI **tidak deterministik**: `Random()` dan delay 2 detik ada di dalam `build`, sehingga test gagal ±30% kali dan lambat. | `Random` dan delay dipindah ke kelas `StatsSimulator` yang disuntikkan lewat `statsSimulatorProvider`; test memakai `FixedRandom` dan `Duration.zero`. |

Temuan tambahan:

1. `retry()` memanggil `build` secara manual dan menulis `state = AsyncLoading()` sehingga data lama hilang dari layar. Saya ganti dengan `ref.invalidate(statsProvider)`; Riverpod menyimpan nilai lama selama reload, jadi UI menampilkan data lama + `LinearProgressIndicator` (lihat `screenshots/08-stats-refresh-data-lama.png`).
2. Saya sempat mencoba `AsyncLoading().copyWithPrevious(state)` untuk hal yang sama, tetapi `flutter analyze` memberi warning `invalid_use_of_internal_member` di Riverpod 3. Itu alasan kedua memakai `invalidate`.
3. Data statistik di draf AI hardcode (`Total: 10`). Saya hubungkan ke `todoListProvider` sehingga angka mengikuti ToDo yang sebenarnya.
4. Pesan error mentah `Exception: ...` diganti `StatsException` dengan pesan yang bisa dibaca pengguna.
5. Test AI memakai `ProviderContainer()` tanpa `dispose`. Saya pakai `ProviderContainer.test()` yang otomatis dibuang setelah test.
6. Saya menambahkan saklar "Simulasi server gagal" agar state error bisa didemokan kapan saja, tidak menunggu peluang 30%.

## 4. Hasil testing

`flutter analyze`: No issues found. `flutter test`: 18 test lulus (lihat `screenshots/verifikasi-analyze-test.png`). Test yang berkaitan langsung dengan hasil AI:

- `nilai acak 0.29 (< 30%) menghasilkan error`
- `nilai acak 0.30 tepat di batas menghasilkan data`
- `gagal sekali lalu retry (invalidate) berhasil`
- `saklar simulasi gagal memaksa error walau acak sukses`
- `StatsPage menampilkan loading, error + Coba lagi, lalu data` (termasuk refresh dengan data lama)
