import 'package:campus_architecture/core/failures.dart';
import 'package:campus_architecture/core/format.dart';
import 'package:campus_architecture/core/routes.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('routeFromMessage', () {
    test('route kosong, tanpa slash, dan dengan slash', () {
      expect(routeFromMessage({}), '/');
      expect(routeFromMessage({'route': 'pengumuman/3'}), '/pengumuman/3');
      expect(routeFromMessage({'route': '/pengumuman/3'}), '/pengumuman/3');
    });

    test('rute luar / tak dikenal diarahkan ke beranda', () {
      expect(routeFromMessage({'route': 'https://evil.example'}), '/');
      expect(routeFromMessage({'route': '/admin'}), '/');
      expect(routeFromMessage({'route': '/pengumuman/0'}), '/');
    });
  });

  test('formatDateTime dan formatExpiry', () {
    final value = DateTime(2026, 9, 30, 13, 5);
    expect(formatDateTime(value), '30/09/2026 13:05');
    expect(
      formatExpiry(value, now: DateTime(2026, 10, 1)),
      '30/09 13:05:00 (kedaluwarsa)',
    );
    expect(formatExpiry(value, now: DateTime(2026, 9, 1)), '30/09 13:05:00');
  });

  test('maskToken hanya 12 karakter', () {
    expect(maskToken('abcdefghijklmnopqrstuvwxyz'), 'abcdefghijkl…');
    expect(maskToken(null), '-');
  });

  test('messageOf tidak membocorkan exception mentah', () {
    expect(messageOf(const NotFoundFailure()), 'Data tidak ditemukan.');
    expect(
      messageOf(StateError('internal: stack')),
      isNot(contains('internal')),
    );
  });
}
