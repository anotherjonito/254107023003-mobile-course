# AI Prompt Challenge — Minggu 4

AI dipakai untuk merancang repository komentar (bagian AI Challenge). Hasilnya saya periksa dengan AI Verification Checklist, lalu saya perbaiki dan uji.

## 1. Prompt

```text
Buatkan repository layer Flutter untuk endpoint GET /comments?postId={id}
dari JSONPlaceholder menggunakan Dio + flutter_riverpod.
Requirements:
- Model Comment dengan fromJson aman null (postId, id, name, email, body).
- CommentRepository dengan method fetchComments(postId) + timeout 10 detik.
- AsyncNotifierProvider dengan penanganan error otomatis (AsyncError)
  dan fungsi pesan error
  ramah pengguna untuk timeout, connection error, 404, dan 500.
- Satu unit test untuk fromJson dengan field yang hilang.
Jelaskan setiap bagian kode dalam komentar.
```

## 2. Output awal AI (dipersingkat)

```dart
class Comment {
  // ... field postId, id, name, email, body
  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
        postId: json['postId'] as int,
        id: json['id'] as int,
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        body: json['body'] ?? '',
      );
}

class CommentRepository {
  // Dio dibuat di sini dengan baseUrl dan timeout 10 detik
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://jsonplaceholder.typicode.com',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  Future<List<Comment>> fetchComments(int postId) async {
    final res = await _dio.get('/comments', queryParameters: {'postId': postId});
    return (res.data as List).map((e) => Comment.fromJson(e)).toList();
  }
}

String commentErrorMessage(Object e) {
  if (e is DioException) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Waktu koneksi habis';
      case DioExceptionType.connectionError:
        return 'Tidak ada koneksi internet';
      case DioExceptionType.badResponse:
        if (e.response?.statusCode == 404) return 'Komentar tidak ditemukan';
        return 'Terjadi kesalahan server';
      default:
        return 'Terjadi kesalahan';
    }
  }
  return e.toString();
}

void main() {
  test('Comment.fromJson parses complete json', () {
    final c = Comment.fromJson({'postId': 1, 'id': 1, 'name': 'a',
        'email': 'b', 'body': 'c'});
    expect(c.name, 'a');
  });
}
```

## 3. AI Verification Checklist

| Pertanyaan | Temuan | Keputusan |
| --- | --- | --- |
| UI memanggil Dio langsung atau lewat repository? | Lewat repository, tetapi repository **membuat Dio sendiri** dengan baseUrl dan timeout sendiri. | Ditolak. `CommentRepository` menerima `Dio` dari `dioProvider`, sehingga baseUrl/timeout/logging tetap terpusat di `createDio()` dan bisa diganti fake saat test. |
| `fromJson` aman null? | `json['postId'] as int` crash jika field hilang (`type 'Null' is not a subtype of type 'int'`). | Diganti helper `readInt`/`readString` di `lib/data/models/json_read.dart`. |
| Semua `DioExceptionType` dipetakan? | Hanya beberapa tipe + `default`. `sendTimeout` jatuh ke "Terjadi kesalahan", 500 tidak menyebut kode. Pesan non-Dio mengembalikan `e.toString()` mentah ke pengguna. | Satu fungsi `friendlyErrorMessage` di `lib/data/network_errors.dart` dipakai halaman list, paged, detail, dan komentar. Pesan mentah tidak pernah tampil. |
| baseUrl/timeout terpusat? | Tidak (lihat poin pertama). | Terpusat di `createDio()`; baseUrl bisa diganti `--dart-define=API_BASE_URL=...`. |
| Test hanya happy path? | Ya, hanya JSON lengkap. | Ditambah: semua field hilang, `postId` berupa string `"4"`, `email: null`, provider komentar kosong. |
| `flutter analyze` / `flutter test`? | Draf lolos analyze, tetapi test tidak menguji kasus yang membuatnya crash. | Setelah perbaikan: analyze bersih, 20 test lulus. |

Edge case buatan saya sendiri: **angka dikirim sebagai string**. Pola `(json['id'] as num?)?.toInt()` dari codelab memang aman untuk field yang hilang, tetapi tetap crash bila server mengirim `"id": "12"`. `readInt` menerima `num` dan `String`. Dibuktikan test `fromJson menerima angka berbentuk string dan tipe salah` dan `Comment.fromJson: postId string dan email null tidak crash`.

## 4. Temuan lain saat mengerjakan codelab

1. **Dio 5.11 punya `DioExceptionType.transformTimeout`.** Saya menghapus `default` dari `switch` agar setiap tipe dipetakan eksplisit, dan `flutter analyze` langsung memberi error `non_exhaustive_switch_statement`. Tipe ini tidak ada di daftar codelab maupun draf AI. Sekarang dipetakan ke pesan timeout.
2. **`ref.exists` deprecated di Riverpod 3.5.** Pesan deprecation menyarankan `provider.exist`, tetapi getter yang benar adalah `provider.exists` (dicek langsung di source `riverpod-3.5.0`).
3. **Listener scroll tidak pernah terpanggil jika 10 item belum memenuhi layar.** Dengan tile satu baris dari codelab (±56 dp × 10) di Pixel 10 Pro portrait, list tidak bisa di-scroll sehingga halaman 2 tidak pernah dimuat. Saya menambahkan pengecekan setelah frame dirender.
4. **Retry halaman pertama tanpa indikator.** Di codelab, menekan "Coba lagi" tidak menampilkan loading. Saya menambahkan `isLoadingFirst`.
5. **Error halaman berikutnya hilang diam-diam.** Saya menambahkan footer berisi pesan dan tombol "Coba muat halaman berikutnya".
6. **Izin INTERNET hanya ada di manifest debug.** Build release tidak bisa mengakses jaringan, jadi izin ditambahkan di `src/main/AndroidManifest.xml`.

## 5. Hasil uji di emulator

| Skenario | Cara | Hasil |
| --- | --- | --- |
| Normal | JSONPlaceholder | Halaman 1 tampil, scroll sampai 100 post, footer "Semua data termuat." |
| Mode pesawat | `adb shell cmd connectivity airplane-mode enable` lalu Muat ulang | "Tidak dapat terhubung ke server. Periksa internet Anda." |
| Online kembali | Matikan mode pesawat → Coba lagi | Daftar 100 post tampil lagi |
| Timeout | `dart run tool/mock_server.dart slow` (balas 15 detik) | Spinner, lalu setelah 10 detik "Koneksi lambat atau timeout…" (log server mencatat `GET /posts?_page=1&_limit=10`) |
| Empty | `mock_server.dart empty` | "Belum ada data dari server." |
| HTTP 500 | `mock_server.dart error` | "Server bermasalah (500). Coba lagi nanti." |
| URL salah | Base URL `http://10.0.2.2:8080` saat server dimatikan | "Tidak dapat terhubung ke server…" |
