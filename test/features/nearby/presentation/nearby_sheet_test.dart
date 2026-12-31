import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/nearby/presentation/home_screen.dart';
import 'package:salam/features/nearby/presentation/nearby_card.dart';

import '../../../support/auth_data.dart';
import '../../../support/fake_reporting.dart';
import '../../../support/phone_view.dart';
import '../../../support/pump_component.dart';
import '../../../support/report_data.dart';

void main() {
  late FakeReporting fake;
  setUp(() => fake = FakeReporting()..nearby = [nearbyJson()]);

  Future<void> open(WidgetTester tester) async {
    usePhoneView(tester, const Size(360, 1200));
    await pumpComponent(
      tester,
      HomeScreen(onReport: () {}, onOpenMine: (_) {}),
      overrides: [
        ...fake.overrides,
        sessionProvider.overrideWithBuild(
          (ref, _) => SignedIn(savedSession().user),
        ),
      ],
    );
    await tester.pump();
    await tester.pump();
    await tester.tap(find.byType(NearbyCard));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Finder inCard(String text) =>
      find.descendant(of: find.byType(NearbyCard), matching: find.text(text));

  testWidgets('confirms, updates the list behind, and undoes', (tester) async {
    await open(tester);
    await tap(tester, 'I see it too');
    expect(fake.calls.last, 'confirm report-1');
    expect(inCard('You have already confirmed it.'), findsOneWidget);
    expect(find.text('I see it too'), findsNothing);

    await tap(tester, 'Undo');
    expect(fake.calls.last, 'withdraw report-1');
    expect(inCard('Confirmed by 2 people'), findsOneWidget);
    expect(find.text('I see it too'), findsOneWidget);
  });

  testWidgets('says when the report changed, and reads the list again', (
    tester,
  ) async {
    await open(tester);
    fake
      ..confirmFailure = const ConflictFailure()
      ..nearby = [];
    await tap(tester, 'I see it too');

    expect(find.textContaining('can no longer be confirmed'), findsOneWidget);
    expect(find.text('I see it too'), findsNothing);
    expect(find.byType(NearbyCard), findsNothing);
  });

  testWidgets('can try again without internet', (tester) async {
    await open(tester);
    fake.confirmFailure = const NetworkFailure();
    await tap(tester, 'I see it too');
    expect(find.textContaining('cannot be reached'), findsOneWidget);

    fake.confirmFailure = null;
    await tap(tester, 'I see it too');
    expect(find.textContaining('cannot be reached'), findsNothing);
    expect(inCard('You have already confirmed it.'), findsOneWidget);
  });
}
