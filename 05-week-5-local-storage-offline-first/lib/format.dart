String _two(int value) => value.toString().padLeft(2, '0');

/// Format singkat tanpa package intl, mis. `07/12 14:05`.
String shortDateTime(DateTime value) {
  final local = value.toLocal();
  return '${_two(local.day)}/${_two(local.month)} '
      '${_two(local.hour)}:${_two(local.minute)}';
}
