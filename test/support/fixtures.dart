import 'dart:convert';
import 'dart:io';

/// A real answer of the server, from `test/fixtures/reports/`. Each call gives a
/// new copy, that a test can change.
Map<String, Object?> reportFixture(String name) =>
    jsonDecode(File('test/fixtures/reports/$name.json').readAsStringSync())
        as Map<String, Object?>;
