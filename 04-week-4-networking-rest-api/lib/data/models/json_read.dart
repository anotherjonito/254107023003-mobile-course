/// Pembaca field JSON yang aman null dan aman tipe.
///
/// Pola `json['id'] as num?` dari codelab tetap crash bila server mengirim
/// angka sebagai string (`"7"`). Kedua bentuk diterima di sini.
int readInt(Object? value, {int fallback = 0}) => switch (value) {
  final num number => number.toInt(),
  final String text => int.tryParse(text.trim()) ?? fallback,
  _ => fallback,
};

String readString(Object? value, {String fallback = ''}) => switch (value) {
  final String text => text,
  null => fallback,
  _ => '$value',
};
