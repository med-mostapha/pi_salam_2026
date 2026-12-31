import 'package:intl/intl.dart';

/// A date with its time, in [language], always with the digits 0 to 9.
///
/// By default, intl writes Arabic dates with other digits than Arabic numbers.
String formatDateTime(DateTime date, String language) {
  final format = DateFormat.yMMMd(language).add_Hm()..useNativeDigits = false;
  return format.format(date);
}
