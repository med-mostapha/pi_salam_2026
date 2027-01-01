import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/bottom_bar.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/drafts/data/saved_draft.dart';
import 'package:salam/features/drafts/presentation/draft_card.dart';
import 'package:salam/l10n/language.dart';

import '../../support/auth_data.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_drafts.dart';
import '../../support/fake_reporting.dart';
import '../../support/local_server.dart';
import '../../support/phone_view.dart';
import '../../support/report_data.dart';

/// Saves a report, then finds it again in the real app.
void main() {
  late FakeReporting fake;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeReporting();
  });

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  Future<void> start(WidgetTester tester) async {
    usePhoneView(tester, const Size(360, 720));
    await tester.pumpWidget(
      SalamRoot(
        key: UniqueKey(),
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
  }

  Future<void> openDrafts(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(BottomBar),
        matching: find.text('Reports'),
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, 'Drafts');
  }

  testWidgets('offline at the nearby check: saved, and sent after a restart', (
    tester,
  ) async {
    fake.nearbyFailure = const NetworkFailure();
    await start(tester);
    await tap(tester, 'Report');
    await tap(tester, 'Take a photo');
    await tap(tester, 'Continue');
    await tap(tester, 'Pothole');
    await tap(tester, 'Confirm this place');
    expect(find.textContaining('Looking for'), findsNothing);
    await tap(tester, 'Save draft');
    expect(find.text('Not sent yet'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    fake
      ..nearbyFailure = null
      ..nearby = [nearbyJson()];
    await start(tester);
    await openDrafts(tester);
    expect(find.text('Not finished'), findsOneWidget);
    await tap(tester, 'Pothole');
    await tap(tester, 'Continue');

    // The check of the reports nearby is not skipped.
    expect(find.text('Is it already reported?'), findsOneWidget);
    await tap(tester, 'Mine is different');
    await tester.enterText(find.byType(TextField).first, 'Hole');
    await tester.pumpAndSettle();
    await tap(tester, 'Send report');
    await tap(tester, 'Done');

    expect(fake.drafts, hasLength(1));
    expect(find.byType(DraftCard), findsNothing);
    expect(fake.files, isEmpty);
  });

  testWidgets('a draft can be deleted with its photos', (tester) async {
    await start(tester);
    await tap(tester, 'Report');
    await tap(tester, 'Take a photo');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    await tap(tester, 'Save draft');
    await openDrafts(tester);

    await tap(tester, 'New report');
    await tap(tester, 'Delete draft');
    expect(find.textContaining('Nothing is waiting here'), findsOneWidget);
    expect(fake.savedDrafts.drafts, isEmpty);
    expect(fake.files, isEmpty);
  });

  testWidgets('signing out warns first, then leaves nothing behind', (
    tester,
  ) async {
    final draft = savedDraft('one', state: DraftState.attention);
    await fake.savedDrafts.write(savedSession().user.id, draft);
    fake.files.addAll(draft.content.photos);
    await start(tester);
    await tap(tester, 'Profile');
    await tap(tester, 'Sign out');
    expect(
      find.textContaining('1 report that was not sent will be deleted'),
      findsOneWidget,
    );
    await tap(tester, 'Cancel');
    expect(fake.savedDrafts.drafts, hasLength(1));

    await tap(tester, 'Sign out');
    await tester.tap(find.text('Sign out').last);
    await tester.pumpAndSettle();
    expect(fake.savedDrafts.drafts, isEmpty);
    expect(fake.files, isEmpty);
  });
}
