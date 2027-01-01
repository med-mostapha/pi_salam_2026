import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/bottom_bar.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/drafts/application/sending_queue.dart';
import 'package:salam/l10n/language.dart';

import '../../support/auth_data.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_reporting.dart';
import '../../support/local_server.dart';
import '../../support/phone_view.dart';
import '../../support/report_data.dart';

/// Goes through the whole flow in the real app, as a citizen does.
void main() {
  late FakeReporting fake;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeReporting();
  });

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  /// Opens the flow and stops after the place is confirmed.
  Future<void> reportUntilPlace(WidgetTester tester) async {
    usePhoneView(tester, const Size(360, 720));
    await tester.pumpWidget(
      SalamRoot(
        config: localConfig(8000),
        savedLanguage: AppLanguage.en,
        savedSession: savedSession(),
        overrides: [
          ...fake.overrides,
          authRepositoryProvider.overrideWithValue(FakeAuthRepository()),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Report');
    await tap(tester, 'Take a photo');
    await tap(tester, 'Continue');
    await tap(tester, 'Pothole');
    await tester.drag(find.byType(FlutterMap), const Offset(0, 40));
    await tester.pumpAndSettle();
    await tap(tester, 'Confirm this place');
  }

  Future<void> describe(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.byType(TextField).first);
    await tester.enterText(find.byType(TextField).first, text);
    await tester.pumpAndSettle();
  }

  testWidgets('a new problem: photo, place, description, receipt', (
    tester,
  ) async {
    await reportUntilPlace(tester);
    expect(find.text('Check and send'), findsOneWidget);
    await describe(tester, 'A deep hole');
    await tap(tester, 'Send report');

    expect(find.text('BLG-7K2M9QXA'), findsOneWidget);
    final sent = fake.drafts.single;
    expect(sent.photos, ['/ready/1.jpg']);
    expect(sent.category!.code, 'pothole');
    expect(sent.position!.accuracy, 0);
    expect(sent.description, 'A deep hole');

    await tap(tester, 'Done');
    expect(find.byType(BottomBar), findsOneWidget);
    expect(fake.files, isEmpty);
  });

  testWidgets('a known problem: confirmed, and nothing is sent', (
    tester,
  ) async {
    fake.nearby = [nearbyJson()];
    await reportUntilPlace(tester);
    await tap(tester, 'It is this one');
    expect(find.text('Thank you for confirming'), findsOneWidget);
    await tap(tester, 'Done');

    expect(fake.calls, contains('confirm report-1'));
    expect(fake.drafts, isEmpty);
    expect(fake.files, isEmpty);
    expect(find.byType(BottomBar), findsOneWidget);
  });

  testWidgets('a cut connection: the same report leaves later', (tester) async {
    fake.nearby = [nearbyJson()];
    await reportUntilPlace(tester);
    await tap(tester, 'Mine is different');
    await describe(tester, 'Another hole');
    fake.sendFailure = const NetworkFailure();
    await tap(tester, 'Send report');
    expect(find.textContaining('never sent twice'), findsOneWidget);
    await tap(tester, 'Done');
    expect(find.text('Waiting to be sent'), findsOneWidget);

    // The first try had arrived: only its answer was lost.
    fake
      ..sendFailure = null
      ..isNew = false;
    await tester.pump(SendingQueue.delays.first);
    await tester.pumpAndSettle();
    expect(find.text('Report BLG-7K2M9QXA was sent.'), findsOneWidget);
    expect(find.text('Waiting to be sent'), findsNothing);
    expect(fake.files, isEmpty);
    final [first, second] = fake.drafts;
    expect(second.toJson(), first.toJson());
  });

  testWidgets('a second report starts empty, with its own reference', (
    tester,
  ) async {
    await reportUntilPlace(tester);
    await describe(tester, 'First');
    await tap(tester, 'Send report');
    await tap(tester, 'Done');

    await tap(tester, 'Report');
    expect(find.text('Take a photo'), findsOneWidget);
    await tap(tester, 'Take a photo');
    await tap(tester, 'Continue');
    await tap(tester, 'Pothole');
    await tap(tester, 'Confirm this place');
    expect(find.text('First'), findsNothing);
    await describe(tester, 'Second');
    await tap(tester, 'Send report');

    final [first, second] = fake.drafts;
    expect(second.clientRef, isNot(first.clientRef));
    expect(second.photos, hasLength(1));
  });
}
