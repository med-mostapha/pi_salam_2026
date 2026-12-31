import 'package:flutter_test/flutter_test.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/presentation/report_card.dart';

import '../../support/fixtures.dart';
import '../../support/pump_component.dart';

void main() {
  Map<String, Object?> json(String name) =>
      reportFixture(name)..['cover'] = null;

  testWidgets('shows what the citizen needs to recognise it', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      ReportCard(MyReport.fromJson(json('closed')), onTap: () => taps++),
    );

    expect(find.text('Pothole'), findsOneWidget);
    expect(find.text('Resolved'), findsOneWidget);
    expect(find.textContaining('Dec 31, 2026'), findsOneWidget);
    expect(find.textContaining('Joined'), findsNothing);
    await tester.tap(find.byType(ReportCard));
    expect(taps, 1);
  });

  testWidgets('marks a grouped report, in Arabic', (tester) async {
    await pumpComponent(
      tester,
      ReportCard(MyReport.fromJson(json('grouped')), onTap: () {}),
      language: 'ar',
    );

    expect(find.text('حفرة في الطريق'), findsOneWidget);
    expect(find.text('ضُمّ إلى بلاغ آخر'), findsOneWidget);
  });

  testWidgets('a status that the app does not know is shown as such', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      ReportCard(
        MyReport.fromJson(json('closed')..['status'] = 'archived'),
        onTap: () {},
      ),
    );

    expect(find.byType(StatusBadge), findsOneWidget);
    expect(find.text('Unknown status'), findsOneWidget);
  });
}
