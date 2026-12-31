import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/utils/digits.dart';

void main() {
  test('the digits of Arabic and Persian keyboards become 0-9', () {
    expect(toLatinDigits('٠١٢٣٤٥٦٧٨٩'), '0123456789');
    expect(toLatinDigits('۰۱۲۳۴۵۶۷۸۹'), '0123456789');
    expect(toLatinDigits('رمز ١2۳'), 'رمز 123');
  });

  test('everything else is removed', () {
    expect(onlyDigits(' 22-11 ١٢.٢٢ x'), '22111222');
  });

  group('formatter', () {
    TextEditingValue format(String text, {int? cursor}) =>
        const DigitsFormatter(6).formatEditUpdate(
          TextEditingValue.empty,
          TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: cursor ?? text.length),
          ),
        );

    test('keeps the first digits of each SMS text of the server', () {
      for (final text in [
        'Balagh : votre code est 123456. Il expire dans 5 minutes.',
        'بلاغ: رمزك هو 123456. تنتهي صلاحيته بعد 5 دقائق.',
        'Balagh: your code is 123456. It expires in 5 minutes.',
        '١٢٣٤٥٦',
      ]) {
        final value = format(text);
        expect(value.text, '123456');
        expect(value.selection.end, 6);
      }
    });

    test('leaves the cursor where the user is typing', () {
      expect(format('1٩234', cursor: 2).selection.end, 2);
      expect(format('1x234', cursor: 2).selection.end, 1);
    });

    test('accepts a text without a cursor', () {
      final value = const DigitsFormatter(6).formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(text: '12'),
      );
      expect(value.text, '12');
      expect(value.selection.end, 2);
    });
  });
}
