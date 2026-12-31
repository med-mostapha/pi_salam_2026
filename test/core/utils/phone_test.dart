import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/utils/phone.dart';

void main() {
  test('accepts the usual ways to write a number', () {
    for (final text in [
      '22111222',
      '22 11 12 22',
      '22-11-12-22',
      '+222 22 11 12 22',
      '0022222111222',
      '22222111222',
      '٢٢١١١٢٢٢',
      '+٢٢٢ ٢٢١١١٢٢٢',
    ]) {
      expect(toServerPhone(text), '+22222111222', reason: text);
    }
  });

  test('keeps a number that starts like the country code', () {
    expect(toServerPhone('22211122'), '+22222211122');
    expect(nationalNumber('222111'), '222111');
  });

  test('refuses any other length', () {
    for (final text in ['', '2211122', '221112223', '+33612345678', 'abc']) {
      expect(toServerPhone(text), isNull, reason: text);
    }
  });

  test('shows a number in groups, from left to right', () {
    expect(
      displayPhone('+22222111222'),
      '\u2066+222\u00A022\u00A011\u00A012\u00A022\u2069',
    );
    expect(displayPhone('+33612345678'), '\u2066+33612345678\u2069');
  });
}
