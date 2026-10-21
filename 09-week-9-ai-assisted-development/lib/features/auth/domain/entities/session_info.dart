/// Ringkasan sesi untuk ditampilkan. Token sudah dipotong di layer data,
/// sehingga token penuh tidak pernah sampai ke presentation.
class SessionInfo {
  const SessionInfo({
    required this.accessPreview,
    required this.accessExpiry,
    required this.refreshPreview,
    required this.refreshExpiry,
  });

  final String accessPreview;
  final DateTime? accessExpiry;
  final String refreshPreview;
  final DateTime? refreshExpiry;
}
