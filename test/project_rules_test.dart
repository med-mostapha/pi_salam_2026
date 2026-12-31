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
