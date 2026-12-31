import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_paths.dart';

void main() {
  test('every path in the file starts and ends with a slash', () {
    final source = File('lib/core/network/api_paths.dart').readAsStringSync();
    final paths = RegExp("'([^']*)'")
        .allMatches(source)
        .map((match) => match.group(1)!)
        .toList();

    expect(paths, hasLength(15));
    for (final path in paths) {
      expect(path, startsWith('/'));
      expect(path, endsWith('/'), reason: 'Django needs the final slash.');
    }
  });

  test('identifiers are placed in the path', () {
    const id = '0b6f3c1e-8d2a-4a57-9f0e-2d1c5b7a9e10';

    expect(ApiPaths.report(id), '/api/v1/reports/$id/');
    expect(ApiPaths.confirmReport(id), '/api/v1/reports/$id/confirm/');
    expect(ApiPaths.readNotification(id), '/api/v1/notifications/$id/read/');
  });
}
