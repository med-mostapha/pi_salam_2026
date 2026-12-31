import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/design/font_licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('each font is bundled in regular and bold', () async {
    final manifest = await rootBundle.loadStructuredData(
      'FontManifest.json',
      (json) async => jsonDecode(json) as List<Object?>,
    );
    final fonts = {
      for (final font in manifest.cast<Map<String, Object?>>())
        font['family']: [
          for (final file
              in (font['fonts']! as List<Object?>).cast<Map<String, Object?>>())
            file['weight'] ?? 400,
        ],
    };

    for (final family in ['Arimo', 'NotoSansArabic']) {
      expect(fonts, containsPair(family, [400, 700]));
    }
  });

  test('the license page shows the license of each font', () async {
    registerFontLicenses();

    final entries = await LicenseRegistry.licenses.toList();
    for (final (font, authors) in [
      ('Arimo', 'The Arimo Project Authors'),
      ('Noto Sans Arabic', 'The Noto Project Authors'),
    ]) {
      final entry = entries.singleWhere((e) => e.packages.contains(font));
      final text = entry.paragraphs.map((p) => p.text).join('\n');
      expect(text, contains(authors));
      expect(text, contains('SIL OPEN FONT LICENSE Version 1.1'));
    }
  });
}
