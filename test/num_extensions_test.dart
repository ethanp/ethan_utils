import 'package:ethan_utils/ethan_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('byte sizes read as Finder shows them', () {
    expect(
      [0, 1, 999, 1000, 3936, 9949, 9950, 61928, 999499, 999500, 6154068]
          .map((byteCount) => byteCount.asByteSize),
      [
        '0 bytes',
        '1 byte',
        '999 bytes',
        '1 KB',
        '3.9 KB',
        '9.9 KB',
        '10 KB',
        '62 KB',
        '999 KB',
        '1 MB',
        '6.2 MB',
      ],
    );
    expect(1300000000.asByteSize, '1.3 GB');
  });

  test('counts are grouped by thousands', () {
    expect(0.withThousandsSeparators, '0');
    expect(77447.withThousandsSeparators, '77,447');
  });
}
