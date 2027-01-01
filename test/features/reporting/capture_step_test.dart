import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/design/widgets/report_photo.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/photo_camera.dart';
import 'package:salam/features/reporting/presentation/capture_step.dart';

import '../../support/fake_reporting.dart';
import '../../support/pump_component.dart';

void main() {
  late FakeReporting fake;
  setUp(() => fake = FakeReporting());

  Future<void> open(WidgetTester tester) => pumpComponent(
    tester,
    ProviderScope(
      overrides: fake.overrides,
      child: CaptureStep(onLeave: () {}),
    ),
  );
  ReportFlow flow(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(CaptureStep)))
          .read(reportFlowProvider);

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('a photo is needed to go on', (tester) async {
    await open(tester);
    expect(find.text('Continue'), findsNothing);

    await tap(tester, 'Take a photo');
    expect(find.byType(ReportPhoto), findsOneWidget);
    expect(find.text('Photos: 1 of 5'), findsOneWidget);

    await tap(tester, 'Continue');
    expect(flow(tester).step, ReportStep.category);
  });

  testWidgets('takes a photo again, and removes the last one', (tester) async {
    await open(tester);
    await tap(tester, 'Take a photo');
    await tester.tap(find.byType(ReportPhoto));
    await tester.pumpAndSettle();
    await tap(tester, 'Take it again');
    expect(flow(tester).draft.photos, ['/ready/2.jpg']);

    await tester.tap(find.byType(ReportPhoto));
    await tester.pumpAndSettle();
    await tap(tester, 'Remove');
    expect(find.byType(ReportPhoto), findsNothing);
    expect(find.text('Continue'), findsNothing);
  });

  testWidgets('offers no sixth photo', (tester) async {
    await open(tester);
    await tap(tester, 'Take a photo');
    for (var i = 0; i < 4; i++) {
      await tap(tester, 'Add a photo');
    }

    expect(find.text('Photos: 5 of 5'), findsOneWidget);
    expect(find.text('Add a photo'), findsNothing);
  });

  testWidgets('waits while the photo is made ready', (tester) async {
    await open(tester);
    await tap(tester, 'Take a photo');
    fake.pause = Completer();
    await tester.ensureVisible(find.text('Add a photo'));
    await tester.tap(find.text('Add a photo'));
    await tester.pump();
    await tester.tap(find.text('Continue'), warnIfMissed: false);
    await tester.pump();
    expect(flow(tester).step, ReportStep.capture);

    fake.pause!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Photos: 2 of 5'), findsOneWidget);
  });

  testWidgets('says when the camera cannot be opened', (tester) async {
    fake.cameraFailure = const CameraFailure();
    await open(tester);
    await tap(tester, 'Take a photo');

    expect(find.text('The camera could not be opened.'), findsOneWidget);
    expect(find.text('Take a photo'), findsOneWidget);
  });
}
