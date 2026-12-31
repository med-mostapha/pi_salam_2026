import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/presentation/category_step.dart';

import '../../support/fake_reporting.dart';
import '../../support/pump_component.dart';

void main() {
  late FakeReporting fake;
  setUp(() => fake = FakeReporting());

  Future<void> open(WidgetTester tester, [String language = 'en']) async {
    await pumpComponent(
      tester,
      ProviderScope(
        retry: neverRetry,
        overrides: fake.overrides,
        child: CategoryStep(onLeave: () {}),
      ),
      language: language,
    );
    await tester.pump();
  }

  for (final (language, road, pothole, others, other) in [
    ('en', 'Road damage', 'Pothole', 'Other problems', 'Other incident'),
    (
      'fr',
      'Dégâts sur la route',
      'Nid-de-poule',
      'Autres problèmes',
      'Autre incident',
    ),
    ('ar', 'أضرار الطريق', 'حفرة في الطريق', 'مشاكل أخرى', 'حادث آخر'),
  ]) {
    testWidgets('$language: the categories are under their group', (
      tester,
    ) async {
      await open(tester, language);

      final heights = [
        for (final text in [road, pothole, others, other])
          tester.getCenter(find.text(text)).dy,
      ];
      expect(heights, [...heights]..sort());
    });
  }

  testWidgets('never offers an emergency', (tester) async {
    await open(tester);

    expect(
      fake.categories.map((category) => category['name_en']),
      contains('Fire'),
      reason: 'The server does send it.',
    );
    expect(find.text('Fire'), findsNothing);
  });

  testWidgets('a choice goes to the next step', (tester) async {
    await open(tester);
    await tester.tap(find.text('Pothole'));

    final flow = ProviderScope.containerOf(
      tester.element(find.byType(CategoryStep)),
    ).read(reportFlowProvider);
    expect(flow.draft.category!.code, 'pothole');
    expect(flow.draft.category!.duplicateRadius, 30);
    expect(flow.step, ReportStep.location);
  });

  testWidgets('shows that it loads, then an error with a retry', (
    tester,
  ) async {
    fake
      ..pause = Completer()
      ..categoryFailure = const NetworkFailure();
    await open(tester);
    expect(find.byType(LoadingCards), findsOneWidget);

    fake.pause!.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be reached'), findsOneWidget);

    fake.categoryFailure = null;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Pothole'), findsOneWidget);
  });
}
