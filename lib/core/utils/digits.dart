import 'dart:math';

import 'package:flutter/services.dart';

/// Writes the Arabic-Indic digits ٠-٩ and the Persian digits ۰-۹ as 0-9.
///
/// The server accepts the other digits in a code, but then finds it wrong.
String toLatinDigits(String text) => text.replaceAllMapped(
  RegExp('[\u0660-\u0669\u06F0-\u06F9]'),
  (match) => '${match[0]!.codeUnitAt(0) & 0xF}',
);

/// The digits of [text] as 0-9, without anything else.
String onlyDigits(String text) =>
    toLatinDigits(text).replaceAll(RegExp('[^0-9]'), '');

/// Keeps the first [length] digits of what is typed or pasted.
class DigitsFormatter extends TextInputFormatter {
  const DigitsFormatter(this.length, {this.clean = onlyDigits});

  final int length;

  /// Finds the digits in the text.
  final String Function(String text) clean;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    final digits = clean(text);
    final kept = digits.substring(0, min(length, digits.length));
    final cursor = newValue.selection.end;
    // Counted from the end, because a country code can disappear at the start.
    final after = cursor < 0 ? 0 : onlyDigits(text.substring(cursor)).length;

    return TextEditingValue(
      text: kept,
      selection: TextSelection.collapsed(
        offset: (digits.length - after).clamp(0, kept.length),
      ),
    );
  }
}
