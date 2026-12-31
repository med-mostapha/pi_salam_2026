import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/presentation/report_screen.dart';

import '../../support/fake_reporting.dart';
import '../../support/pump_component.dart';
import '../../support/report_data.dart';

void main() {
  late FakeReporting fake;
  late int closed;
  setUp(() {
    fake = FakeReporting();
    closed = 0;
  });

  /// Confirms the first report nearby.
  Future<void> confirm(WidgetTester tester, Map<String, Object?> report) async {
    fake.nearby = [report];
    await pumpComponent(
      tester,
      ProviderScope(
        overrides: fake.overrides,
        child: ReportScreen(onClose: () => closed++),
      ),
    );
    final controller = ProviderScope.containerOf(
      tester.element(find.byType(ReportScreen)),
    ).read(reportFlowProvider.notifier);
    await controller.takePhoto();
    controller.chooseCategory(Category.fromJson(categoryJson()));
    await controller.choosePosition(const ReportPosition(LatLng(18.1, -15.9)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('It is this one'));
    await tester.tap(find.text('It is this one'));
    await tester.pumpAndSettle();
  }

  testWidgets('says that the photo was not sent, then closes', (tester) async {
    await confirm(tester, nearbyJson());
    expect(find.textContaining('Your photo was not sent'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pump();
    expect(closed, 1);
    expect(fake.files, isEmpty);
  });

  testWidgets('Undo returns to the list with the photo', (tester) async {
    await confirm(tester, nearbyJson());
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(fake.calls, contains('withdraw report-1'));
    expect(find.text('It is this one'), findsOneWidget);
    expect(fake.files, hasLength(1));
  });

  testWidgets('says when it is too late to undo', (tester) async {
    await confirm(tester, nearbyJson());
    fake.confirmFailure = const ConflictFailure();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(find.textContaining('can no longer be undone'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
  });

  for (final (report, text) in [
    (nearbyJson(isMine: true), 'You already reported it'),
    (nearbyJson(isConfirmedByMe: true), 'You had already confirmed'),
  ]) {
    testWidgets('$text: nothing to undo', (tester) async {
      await confirm(tester, report);

      expect(find.textContaining(text), findsOneWidget);
      expect(find.text('Undo'), findsNothing);
    });
  }

  testWidgets('the Back button of the phone closes too', (tester) async {
    await confirm(tester, nearbyJson());
    await tester.binding.handlePopRoute();
    await tester.pump();

    expect(closed, 1);
  });
}
