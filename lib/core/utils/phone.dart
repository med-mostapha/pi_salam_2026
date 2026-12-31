import 'package:salam/core/utils/digits.dart';

/// Mauritania. The server uses the same country for a number without a code.
const countryCode = '+222';

/// How many digits follow the country code.
const phoneLength = 8;

/// The digits after the country code, from any way of writing the number.
///
/// Gives the text as it is, without its other characters, when it is too short
/// to contain the country code.
String nationalNumber(String text) {
  final digits = onlyDigits(text);
  for (final prefix in ['222', '00222']) {
    if (digits.startsWith(prefix) &&
        digits.length == prefix.length + phoneLength) {
      return digits.substring(prefix.length);
    }
  }
  return digits;
}

/// The number as the server stores it, or null when it cannot be one.
///
/// The server also checks that the number exists.
String? toServerPhone(String text) {
  final number = nationalNumber(text);
  return number.length == phoneLength ? '$countryCode$number' : null;
}

/// The number in groups, such as `+222 22 11 12 22`.
///
/// Invisible marks keep it from left to right inside an Arabic sentence. A new
/// line can only start after the country code.
String displayPhone(String phone) {
  final number = nationalNumber(phone);
  final text = number.length == phoneLength
      ? '$countryCode ${[for (var i = 0; i < phoneLength; i += 2) number.substring(i, i + 2)].join('\u00A0')}'
      : phone;
  return '\u2066$text\u2069';
}
