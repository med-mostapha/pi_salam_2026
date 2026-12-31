import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const _licenses = {
  'Arimo': 'assets/fonts/licenses/Arimo-OFL.txt',
  'Noto Sans Arabic': 'assets/fonts/licenses/NotoSansArabic-OFL.txt',
};

/// Adds the bundled fonts to the license page. Their license requires it.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final MapEntry(key: font, value: file) in _licenses.entries) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString(file));
    }
  });
}
