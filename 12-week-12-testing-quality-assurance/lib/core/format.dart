String _two(int value) => value.toString().padLeft(2, '0');

/// `30/09/2026 13:15` (waktu lokal).
String formatDateTime(DateTime value) {
  final local = value.toLocal();
  return '${_two(local.day)}/${_two(local.month)}/${local.year} '
      '${_two(local.hour)}:${_two(local.minute)}';
}

/// `07/12 01:20:17` untuk masa berlaku token.
String formatExpiry(DateTime value, {required DateTime now}) {
  final local = value.toLocal();
  final text =
      '${_two(local.day)}/${_two(local.month)} '
      '${_two(local.hour)}:${_two(local.minute)}:${_two(local.second)}';
  return value.isBefore(now) ? '$text (kedaluwarsa)' : text;
}

/// Token hanya boleh tampil 12 karakter pertama.
String maskToken(String? token) {
  if (token == null || token.isEmpty) return '-';
  return token.length <= 12 ? '••••' : '${token.substring(0, 12)}…';
}
