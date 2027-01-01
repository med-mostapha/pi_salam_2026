import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/bottom_bar.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/storage/token_store.dart';
import 'package:salam/features/auth/data/auth_repository.dart';
import 'package:salam/features/reporting/presentation/capture_step.dart';
import 'package:salam/l10n/language.dart';

import '../../support/auth_data.dart';
import '../../support/fake_auth_repository.dart';
import '../../support/fake_reporting.dart';
import '../../support/local_server.dart';
import '../../support/phone_view.dart';

void main() {
  late FakeReporting fake;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    fake = FakeReporting();
  });

  Future<void> startApp(WidgetTester tester) async {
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
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openWithPhoto(WidgetTester tester) async {
    await startApp(tester);
    await tap(tester, find.text('Report'));
    await tap(tester, find.text('Take a photo'));
  }

  testWidgets('asks nothing when there is nothing to lose', (tester) async {
    await startApp(tester);
    await tap(tester, find.text('Report'));
    await tap(tester, find.byTooltip('Close'));

    expect(find.byType(BottomBar), findsOneWidget);
  });

  testWidgets('asks before a photo is lost', (tester) async {
    await openWithPhoto(tester);
    await tap(tester, find.byTooltip('Close'));
    expect(find.text('Finish it later?'), findsOneWidget);

    await tap(tester, find.text('Cancel'));
    expect(find.byType(ReportPhoto), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tap(tester, find.text('Delete draft'));
    expect(find.byType(BottomBar), findsOneWidget);
    expect(fake.files, isEmpty);

    await tap(tester, find.text('Report'));
    expect(find.byType(ReportPhoto), findsNothing);
  });

  testWidgets('Back goes one step back without a question', (tester) async {
    await openWithPhoto(tester);
    await tap(tester, find.text('Continue'));
    await tap(tester, find.text('Pothole'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('What is the problem?'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(ReportPhoto), findsOneWidget);
  });

  testWidgets('the page does not go back to step 1 while it closes', (
    tester,
  ) async {
    await openWithPhoto(tester);
    await tap(tester, find.byTooltip('Close'));
    await tester.tap(find.text('Delete draft'));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      expect(find.text('Take a photo'), findsNothing);
    }
    await tester.pumpAndSettle();
  });

  testWidgets('the draft waits when the session expires', (tester) async {
    await openWithPhoto(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SalamApp)),
    );
    await container.read(tokenStoreProvider).expire();
    await tester.pumpAndSettle();
    expect(find.text('Your phone number'), findsOneWidget);
    expect(fake.files, hasLength(1));

    await tester.enterText(find.byType(EditableText), '22111222');
    await tap(tester, find.text('Send the code'));
    await tester.enterText(find.byType(EditableText), '123456');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Report'));
    expect(find.byType(ReportPhoto), findsOneWidget);
  });

  testWidgets('a photo lost by Android opens the flow at the start', (
    tester,
  ) async {
    fake.lostPhoto = '/cache/lost.jpg';
    await startApp(tester);
    expect(find.byType(ReportPhoto), findsOneWidget);

    unawaited(tester.binding.handlePopRoute());
    await tester.pumpAndSettle();
    await tap(tester, find.text('Delete draft'));
    expect(find.byType(BottomBar), findsOneWidget);
  });

  testWidgets('keeps the draft for later', (tester) async {
    await openWithPhoto(tester);
    await tap(tester, find.byTooltip('Close'));
    await tap(tester, find.text('Save draft'));
    expect(find.byType(BottomBar), findsOneWidget);
    expect(fake.files, hasLength(1));
    expect(fake.savedDrafts.drafts.values.single.isOpen, isFalse);

    await tap(tester, find.text('Report'));
    expect(find.byType(ReportPhoto), findsNothing, reason: 'A new report.');
  });
}
