/// Menggabungkan hasil pindai ke kotak cari.
///
/// Jika pengguna mengubah teks setelah pemindaian dimulai, ketikan itu
/// dipertahankan. Hasil kosong juga tidak menghapus kueri yang ada.
String queryFromRecognizedText({
  required String currentQuery,
  required String queryWhenScanStarted,
  required String recognized,
}) {
  if (currentQuery != queryWhenScanStarted) return currentQuery;
  final words = recognized
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty);
  if (words.isEmpty) return currentQuery;
  return words.first.toLowerCase();
}
