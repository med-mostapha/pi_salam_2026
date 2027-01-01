import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/presentation/existing_step.dart';

import '../../support/fake_reporting.dart';
import '../../support/pump_component.dart';
import '../../support/report_data.dart';

void main() {
  late FakeReporting fake;
  late ProviderContainer container;

  setUp(() => fake = FakeReporting());

  /// Shows the step while it searches.
  Future<void> open(WidgetTester tester, {String language = 'en'}) async {
    await pumpComponent(
      tester,
      ProviderScope(
        retry: neverRetry,
        overrides: fake.overrides,
        child: ExistingStep(onSave: () {}, onLeave: () {}),
      ),
      language: language,
    );
    container = ProviderScope.containerOf(
      tester.element(find.byType(ExistingStep)),
    );
    final controller = container.read(reportFlowProvider.notifier)
      ..chooseCategory(Category.fromJson(categoryJson()));
    unawaited(
      controller.choosePosition(const ReportPosition(LatLng(18.1, -15.9))),
    );
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String text, {int at = 0}) async {
    await tester.ensureVisible(find.text(text).at(at));
    await tester.tap(find.text(text).at(at));
    await tester.pumpAndSettle();
  }

  testWidgets('shows what the server says of each report', (tester) async {
    fake.nearby = [
      nearbyJson(),
      nearbyJson(
        id: 'report-2',
        status: 'submitted',
        description: '',
        distance: 25,
        isMine: true,
      ),
      nearbyJson(id: 'report-3', isConfirmedByMe: true),
    ];
    await open(tester);

    expect(find.text('Is it already reported?'), findsOneWidget);
    expect(find.textContaining('A deep hole'), findsNWidgets(2));
    expect(find.text('Confirmed by 2 people'), findsOneWidget);
    expect(find.textContaining('12 m away'), findsNWidgets(2));
    expect(find.textContaining('once it has been verified'), findsOneWidget);
    expect(find.text('You sent this report.'), findsOneWidget);
    expect(find.text('You have already confirmed it.'), findsOneWidget);
  });

  testWidgets('"Mine is different" goes to the last step', (tester) async {
    fake.nearby = [nearbyJson()];
    await open(tester);
    await tap(tester, 'Mine is different');

    expect(container.read(reportFlowProvider).step, ReportStep.submit);
  });

  testWidgets('"It is this one" confirms the right report', (tester) async {
    fake.nearby = [nearbyJson(), nearbyJson(id: 'report-2')];
    await open(tester);
    await tap(tester, 'It is this one', at: 1);

    expect(fake.calls.last, 'confirm report-2');
    expect(container.read(reportFlowProvider).end, isA<ReportConfirmed>());
  });

  testWidgets('says when the list has just changed', (tester) async {
    fake
      ..nearby = [nearbyJson()]
      ..confirmFailure = const ConflictFailure();
    await open(tester);
    await tap(tester, 'It is this one');

    expect(find.textContaining('has just changed'), findsOneWidget);
    expect(find.text('It is this one'), findsOneWidget);
  });

  testWidgets('shows the search, then an error with a retry', (tester) async {
    fake
      ..pause = Completer()
      ..nearbyFailure = const NetworkFailure();
    await open(tester);
    expect(find.byType(LoadingCards), findsOneWidget);

    fake.pause!.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be reached'), findsOneWidget);

    fake
      ..nearbyFailure = null
      ..nearby = [nearbyJson()];
    await tap(tester, 'Try again');
    expect(find.text('It is this one'), findsOneWidget);
  });

  for (final (count, text) in [
    (1, 'أكّده شخص واحد'),
    (2, 'أكّده شخصان'),
    (5, 'أكّده 5 أشخاص'),
    (11, 'أكّده 11 شخصًا'),
    (100, 'أكّده 100 شخص'),
  ]) {
    testWidgets('counts $count in Arabic', (tester) async {
      fake.nearby = [nearbyJson(confirmationCount: count)];
      await open(tester, language: 'ar');

      expect(find.text(text), findsOneWidget);
    });
  }
}
