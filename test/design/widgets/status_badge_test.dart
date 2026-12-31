import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/design/widgets/status_badge.dart';

import '../../support/pump_component.dart';

void main() {
  test('reads every status of the server', () {
    // Report.Status in pi_srv/apps/reports/models.py.
    const server = [
      'submitted',
      'verified',
      'assigned',
      'in_progress',
      'resolved',
      'closed',
      'rejected',
    ];

    expect(
      [for (final name in server) ReportStatus.parse(name).serverName],
      [...server],
    );
    expect(ReportStatus.values, hasLength(server.length + 1));
  });

  test('accepts a status that does not exist yet', () {
    expect(ReportStatus.parse('archived'), ReportStatus.unknown);
  });

  for (final language in ['en', 'fr', 'ar']) {
    testWidgets('$language: each status has its own icon and word', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        ListView(
          children: [
            for (final status in ReportStatus.values)
              Align(child: StatusBadge(status)),
          ],
        ),
        language: language,
      );

      final count = ReportStatus.values.length;
      final icons = tester.widgetList<Icon>(find.byType(Icon));
      final texts = tester.widgetList<Text>(find.byType(Text));
      expect({for (final icon in icons) icon.icon}, hasLength(count));
      expect({for (final text in texts) text.data}, hasLength(count));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }
}
