import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/features/nearby/data/nearby_repository.dart';

import '../../../support/local_server.dart';
import '../../../support/report_data.dart';

void main() {
  late List<String> received;
  late Future<void> Function(HttpRequest request) answer;
  late NearbyRepository repository;

  setUp(() async {
    received = [];
    final server = await startLocalServer((request) {
      received.add('${request.method} ${request.uri}');
      return answer(request);
    });
    repository = NearbyRepository(createApiClient(localConfig(server.port)));
  });

  for (final (duplicateRadius, accuracy, radius) in [
    (30, 12.5, 43),
    (30, 0.0, 30),
    (0, 0.0, 10),
    (5, 4.0, 10),
    (1000, 9000.0, 5000),
  ]) {
    test('$duplicateRadius m, known within $accuracy m: $radius m', () {
      expect(
        searchRadius(duplicateRadius: duplicateRadius, accuracy: accuracy),
        radius,
      );
    });
  }

  test('finds the reports of a category around a place', () async {
    answer = (request) => request.answerJson(200, [
      nearbyJson(isConfirmedByMe: true),
      nearbyJson(status: 'submitted', description: ''),
    ]);

    final [first, second] = await repository.find(
      around: const LatLng(18.0866, -15.975),
      radius: 43,
      category: 'pothole',
    );

    expect(received, [
      'GET /api/v1/reports/nearby/'
          '?latitude=18.0866&longitude=-15.975&radius=43&category=pothole',
    ]);
    expect(first.distance, 12);
    expect(first.status, ReportStatus.verified);
    expect(first.confirmationCount, 2);
    expect(first.isConfirmedByMe, isTrue);
    expect(first.isMine, isFalse);
    expect(second.description, isEmpty);
    expect(second.cover, isNull);
  });

  test('confirms a report, and takes it back', () async {
    answer = (request) => request.answerJson(200, {
      'id': 'report-1',
      'confirmation_count': 3,
      'priority': 'low',
    });

    expect(await repository.confirm('report-1'), 3);
    expect(await repository.withdraw('report-1'), 3);

    expect(received, [
      'POST /api/v1/reports/report-1/confirm/',
      'DELETE /api/v1/reports/report-1/confirm/',
    ]);
  });

  test('says when the report has changed', () async {
    answer = (request) => request.answerJson(409, {'detail': 'No longer open'});

    await expectLater(
      repository.confirm('report-1'),
      throwsA(isA<ConflictFailure>()),
    );
  });

  test('an answer without a field is an error', () async {
    answer = (request) =>
        request.answerJson(200, [nearbyJson()..remove('is_mine')]);

    await expectLater(
      repository.find(around: const LatLng(18, -16), radius: 10),
      throwsA(isA<UnexpectedFailure>()),
    );
  });
}
