import 'package:campus_performance/features/announcements/domain/query_from_scan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('hasil pindai mengisi kotak yang masih kosong', () {
    expect(
      queryFromRecognizedText(
        currentQuery: '',
        queryWhenScanStarted: '',
        recognized: 'Seminar\nAula',
      ),
      'seminar',
    );
  });

  test('ketikan yang berubah selama pindai tidak ditimpa', () {
    expect(
      queryFromRecognizedText(
        currentQuery: 'lab',
        queryWhenScanStarted: '',
        recognized: 'seminar',
      ),
      'lab',
    );
  });

  test('hasil kosong tidak menghapus kueri', () {
    expect(
      queryFromRecognizedText(
        currentQuery: 'lab',
        queryWhenScanStarted: 'lab',
        recognized: '   ',
      ),
      'lab',
    );
  });
}
