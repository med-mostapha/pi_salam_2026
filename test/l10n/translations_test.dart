import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../support/pump_component.dart';

void main() {
  final files = {
    for (final language in ['en', 'fr', 'ar'])
      language: jsonDecode(
        File('lib/l10n/app_$language.arb').readAsStringSync(),
      ) as Map<String, Object?>,
  };
  Map<String, String> textsOf(String language) => {
    for (final MapEntry(:key, :value) in files[language]!.entries)
      if (!key.startsWith('@')) key: value! as String,
  };
  Set<String> placeholdersOf(String text) => {
    // `{count}` or `{count, plural, …}`, but not the texts of a plural.
    for (final match in RegExp(r'\{(\w+)[,}]').allMatches(text)) match[1]!,
  };

  test('each English text explains where it is used', () {
    final english = files['en']!;

    for (final key in textsOf('en').keys) {
      final details = english['@$key'] as Map<String, Object?>?;
      expect(details?['description'], isNotNull, reason: key);
    }
  });

  for (final language in ['fr', 'ar']) {
    test('$language has every text, with the same variables', () {
      final english = textsOf('en');
      final texts = textsOf(language);

      expect(texts.keys.toSet(), english.keys.toSet());
      for (final MapEntry(:key, value: text) in texts.entries) {
        expect(text.trim(), isNotEmpty, reason: key);
        expect(
          placeholdersOf(text),
          placeholdersOf(english[key]!),
          reason: key,
        );
      }
    });
  }

  test('Arabic texts are written in Arabic', () {
    const names = {'appTitle', 'languageFrench', 'languageEnglish'};

    for (final MapEntry(:key, value: text) in textsOf('ar').entries) {
      if (names.contains(key)) continue;
      expect(text, matches(RegExp(r'\p{Script=Arabic}', unicode: true)));
    }
  });

  const back = {'en': 'Back', 'fr': 'Retour', 'ar': 'رجوع'};
  for (final MapEntry(key: language, value: text) in back.entries) {
    testWidgets('Material speaks $language too', (tester) async {
      await pumpComponent(tester, const SizedBox(), language: language);

      final context = tester.element(find.byType(SizedBox).first);
      expect(MaterialLocalizations.of(context).backButtonTooltip, text);
    });
  }

  test('Arabic numbers use the digits 0 to 9', () {
    expect(NumberFormat('0', 'ar').format(1234567890), '1234567890');
  });
}
