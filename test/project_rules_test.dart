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
}

Iterable<File> _dartFiles(List<String> folders) => folders
    .expand((folder) => Directory(folder).listSync(recursive: true))
    .whereType<File>()
    .where((file) => file.path.endsWith('.dart'));
