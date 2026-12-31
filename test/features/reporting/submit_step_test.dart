import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/presentation/capture_step.dart';
import 'package:salam/features/reporting/presentation/submit_step.dart';

import '../../support/fake_reporting.dart';
import '../../support/local_server.dart';
import '../../support/pump_component.dart';
import '../../support/report_data.dart';

void main() {
  late FakeReporting fake;
  setUp(() => fake = FakeReporting());

  Future<void> open(WidgetTester tester) => pumpComponent(
    tester,
    ProviderScope(
      overrides: [
        ...fake.overrides,
        appConfigProvider.overrideWithValue(localConfig(8000)),
        reportFlowProvider.overrideWithBuild(
          (ref, _) => ReportFlow(
            step: ReportStep.submit,
            draft: ReportDraft.empty().copyWith(
              photos: ['/ready/1.jpg', '/ready/2.jpg'],
              category: Category.fromJson(categoryJson()),
              position: const ReportPosition(LatLng(18.1, -15.9)),
            ),
          ),
        ),
      ],
      child: SubmitStep(onLeave: () {}),
    ),
  );
  ReportFlow flow(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(SubmitStep)))
          .read(reportFlowProvider);

  Future<void> tapSend(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Send report'));
    await tester.tap(find.text('Send report'));
    await tester.pump();
  }

  testWidgets('shows what will be sent', (tester) async {
    await open(tester);

    expect(find.text('Pothole'), findsOneWidget);
    expect(find.byType(ReportPhoto), findsNWidgets(2));
    expect(find.bySemanticsLabel(RegExp('Map of the place')), findsOneWidget);
    expect(find.textContaining('people nearby can see'), findsOneWidget);
  });

  testWidgets('asks for a description before sending', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, '   ');
    await tapSend(tester);
    expect(find.text('This field is required.'), findsOneWidget);
    expect(fake.drafts, isEmpty);

    await tester.enterText(find.byType(TextField).first, 'Hole');
    await tester.pump();
    expect(find.text('This field is required.'), findsNothing);
  });

  testWidgets('sends the texts and the switch', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, 'A deep hole');
    await tester.enterText(find.byType(TextField).last, 'Market');
    await tester.ensureVisible(find.byType(Switch));
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tapSend(tester);

    final sent = fake.drafts.single;
    expect(sent.description, 'A deep hole');
    expect(sent.landmark, 'Market');
    expect(sent.peopleInDanger, isTrue);
  });

  testWidgets('shows how much is sent, and can be stopped', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, 'Hole');
    fake.pause = Completer();
    await tapSend(tester);
    fake.progress!(0.456);
    await tester.pump();
    expect(find.text('Sending… 45%'), findsOneWidget);
    expect(find.text('Send report'), findsNothing);

    fake.progress!(1);
    await tester.pump();
    expect(find.text('Checking the photos…'), findsOneWidget);

    await tester.ensureVisible(find.text('Stop'));
    await tester.tap(find.text('Stop'));
    await tester.pumpAndSettle();
    expect(find.text('Send report'), findsOneWidget);
    expect(find.text('Hole'), findsOneWidget);
    fake.pause!.complete();
  });

  testWidgets('a failure keeps the texts, and a new try works', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, 'Hole');
    fake.sendFailure = const NetworkFailure();
    await tapSend(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be reached'), findsOneWidget);
    expect(find.text('Hole'), findsOneWidget);

    fake.sendFailure = null;
    await tapSend(tester);
    await tester.pumpAndSettle();
    expect(flow(tester).end, isA<ReportSent>());
    expect(fake.drafts.first.clientRef, fake.drafts.last.clientRef);
  });

  testWidgets('too many reports: waits, then sends', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, 'Hole');
    fake.sendFailure = const TooManyRequestsFailure(
      retryAfter: Duration(seconds: 90),
    );
    await tapSend(tester);
    await tester.pump();
    expect(find.textContaining('Wait 1:'), findsOneWidget);

    fake.sendFailure = null;
    await tapSend(tester);
    expect(fake.drafts, hasLength(1), reason: 'The button is disabled.');
  });

  testWidgets('says that a new try is safe', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, 'Hole');
    fake.sendFailure = const TimeoutFailure();
    await tapSend(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining('never sent twice'), findsOneWidget);
  });

  testWidgets('the texts stop at the limits of the server', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, 'a' * 2100);
    await tester.enterText(find.byType(TextField).last, 'b' * 300);

    expect(flow(tester).draft.description, hasLength(2000));
    expect(flow(tester).draft.landmark, hasLength(255));
  });
}
