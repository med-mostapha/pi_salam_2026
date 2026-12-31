import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/features/my_reports/data/my_report.dart';

import '../../../support/fixtures.dart';

void main() {
  MyReportDetail read(String name) =>
      MyReportDetail.fromJson(reportFixture(name));

  for (final status in ReportStatus.values) {
    if (status == ReportStatus.unknown) continue;
    test('reads a real report that is ${status.serverName}', () {
      final detail = read(status.serverName);

      expect(detail.report.status, status);
      expect(detail.report.reference, startsWith('BLG-'));
      expect(detail.report.category.code, 'pothole');
      expect(detail.report.landmark, 'Near the market');
      expect(detail.report.isGrouped, isFalse);
      expect(detail.before, hasLength(1));
      expect(detail.timeline.first.type, ReportEventType.created);
      expect(detail.isSentBack, isFalse);
    });
  }

  test('separates the photos of the work', () {
    final detail = read('closed');

    expect(detail.after, hasLength(1));
    expect(detail.after, isNot(detail.before));
  });

  test('a grouped report follows the main one', () {
    final detail = read('grouped');

    expect(detail.report.isGrouped, isTrue);
    expect(detail.report.status, ReportStatus.closed);
    expect(detail.after, hasLength(1));
    expect(detail.timeline[1].type, ReportEventType.grouped);
  });

  test('a report that was sent back is in progress again', () {
    final detail = read('sent_back');

    expect(detail.report.status, ReportStatus.inProgress);
    expect(detail.timeline.last.type, ReportEventType.resolved);
    expect(detail.isSentBack, isTrue);
  });

  test('gives the reason of a refusal', () {
    expect(read('rejected').timeline.last.type, ReportEventType.rejected);
    expect(read('rejected').timeline.last.note, contains('does not show'));
  });

  test('values that the app does not know do not crash it', () {
    final json = reportFixture('closed')..['status'] = 'archived';
    (json['timeline']! as List).add({
      'type': 'painted',
      'note': '',
      'created_at': '2027-01-01T08:00:00Z',
    });
    final detail = MyReportDetail.fromJson(json);

    expect(detail.report.status, ReportStatus.unknown);
    expect(detail.timeline.last.type, ReportEventType.unknown);
  });

  test('refuses an answer without its fields', () {
    expect(
      () => MyReport.fromJson(reportFixture('closed')..remove('reference')),
      throwsFormatException,
    );
    expect(
      () => MyReportDetail.fromJson(reportFixture('closed')..remove('photos')),
      throwsFormatException,
    );
  });
}
