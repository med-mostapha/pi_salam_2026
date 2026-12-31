import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Checks the working rules of CLAUDE.md that the analyzer cannot check.
void main() {
  test('material_ui is used instead of the built-in libraries', () {
    final oldLibrary = RegExp(
      r'''^\s*(import|export)\s+['"]package:flutter/(material|cupertino)\.dart['"]''',
      multiLine: true,
    );
    expect(
      oldLibrary.hasMatch("import 'package:flutter/material.dart';"),
      isTrue,
      reason: 'The pattern itself must work.',
    );

    final offenders = [
      for (final file in _dartFiles(['lib', 'test']))
        if (oldLibrary.hasMatch(file.readAsStringSync())) file.path,
    ];

    expect(
      offenders,
      isEmpty,
      reason:
          'Import package:material_ui/material_ui.dart. '
          'Types from the two libraries do not mix.',
    );
  });

  group('screens use the design system', () {
    const named =
        'width|height|size|dimension|spacing|runSpacing|horizontal|vertical|'
        'start|end|top|bottom|left|right|minWidth|minHeight|maxWidth|'
        'maxHeight|thickness|strokeWidth|elevation|iconSize';
    final rules = [
      (
        name: 'no raw color',
        pattern: RegExp(r'\bColor(\.from\w+)?\(|\b(Cupertino)?Colors\.'),
        bad: ['Color(0xFF000000)', 'Color.fromARGB(1, 2, 3, 4)', 'Colors.red'],
        good: ['AppColors.lime', 'color: color'],
        allowed: ['lib/design/tokens/'],
      ),
      (
        name: 'no raw text style',
        pattern: RegExp(r'\bTextStyle\(|\bfont(Size|Weight|Family):'),
        bad: ['TextStyle(height: 1)', 'copyWith(fontSize: 14)'],
        good: ['textTheme.title', 'DefaultTextStyle.merge('],
        allowed: ['lib/design/tokens/'],
      ),
      (
        name: 'no raw size',
        pattern: RegExp(
          '\\b($named):\\s*\\d*\\.?\\d*[1-9]|'
          r'\b(EdgeInsets\.all|Radius\.circular|SizedBox\.square|Size|Offset)'
          r'\(\s*\d*\.?\d*[1-9]',
        ),
        bad: ['SizedBox(height: 8)', 'EdgeInsets.all(12)', 'spacing: 0.5'],
        good: ['height: AppSpacing.space8', 'elevation: 0', 'Size(a, b)'],
        allowed: ['lib/design/tokens/'],
      ),
      (
        name: 'no hard-coded text',
        pattern: RegExp(
          r'''\b(Text\(|(label|title|tooltip|message|semanticsLabel|semanticLabel|hintText|labelText|errorText):)\s*['"][^$'"]*\p{L}{2}''',
          unicode: true,
        ),
        bad: ["Text('Send')", "tooltip: 'إرسال'", 'label: "OK now"'],
        good: ['Text(l10n.actionRetry)', r"Text('$count')", "Text('•')"],
        allowed: <String>[],
      ),
      (
        name: 'no date format of its own',
        pattern: RegExp(r'\bDateFormat\b'),
        bad: ['DateFormat.yMMMd()'],
        good: ['formatDateTime(date, language)'],
        allowed: ['lib/core/utils/dates.dart'],
      ),
    ];

    for (final rule in rules) {
      test(rule.name, () {
        expect(rule.bad.where((code) => !rule.pattern.hasMatch(code)), isEmpty);
        expect(rule.good.where(rule.pattern.hasMatch), isEmpty);

        final offenders = [
          for (final file in _dartFiles(['lib']))
            if (!rule.allowed.any(file.path.startsWith) &&
                !file.path.startsWith('lib/l10n/generated/'))
              for (final match in rule.pattern.allMatches(
                file.readAsStringSync(),
              ))
                '${file.path}: ${match[0]}',
        ];
        expect(offenders, isEmpty);
      });
    }
  });

  test('Android has no dark theme, because the design has none', () {
    // `flutter create` adds this folder. It makes the start of the app and the
    // bar with the Android buttons black on a phone in dark mode.
    final folder = Directory('android/app/src/main/res/values-night');
    expect(folder.existsSync(), isFalse);
  });

  group('Android manifest', () {
    const main = 'android/app/src/main';
    final manifest = File('$main/AndroidManifest.xml').readAsStringSync();

    test('gives release builds access to the internet', () {
      expect(manifest, contains('android.permission.INTERNET'));
    });

    test('keeps the session out of backups and phone transfers', () {
      expect(manifest, contains('android:allowBackup="false"'));
      expect(
        manifest,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );

      final rules = File('$main/res/xml/data_extraction_rules.xml')
          .readAsStringSync();
      for (final section in ['cloud-backup', 'device-transfer']) {
        final content = rules.split('<$section>')[1].split('</$section>')[0];
        for (final domain in ['root', 'file', 'database', 'sharedpref']) {
          expect(content, contains('<exclude domain="$domain" path="."/>'));
        }
        expect(content, isNot(contains('<include')));
      }
    });
  });
}

Iterable<File> _dartFiles(List<String> folders) => folders
    .expand((folder) => Directory(folder).listSync(recursive: true))
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'));
