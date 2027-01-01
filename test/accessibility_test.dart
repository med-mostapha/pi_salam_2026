import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/auth/application/sign_in.dart';
import 'package:salam/l10n/language.dart';

import 'support/auth_data.dart';
import 'support/fake_drafts.dart';
import 'support/fake_my_reports.dart';
import 'support/fake_notifications.dart';
import 'support/fake_reporting.dart';
import 'support/local_server.dart';
import 'support/open_page.dart';
import 'support/phone_view.dart';

/// Opens every page in every language on a small phone, with normal and with
/// very large text.
void main() {
  const pages = {
    AppRoutes.welcome: 640.0,
    AppRoutes.phone: 640.0,
    AppRoutes.code: 640.0,
    AppRoutes.name: 640.0,
    AppRoutes.unsupported: 640.0,
    AppRoutes.home: 640.0,
    AppRoutes.map: 640.0,
    AppRoutes.reports: 640.0,
    AppRoutes.profile: 640.0,
    AppRoutes.newReport: 640.0,
    AppRoutes.editName: 640.0,
    AppRoutes.notifications: 640.0,
    AppRoutes.serverCheck: 640.0,
    // High enough to build every component of the list at once.
    AppRoutes.gallery: 9000.0,
  };

  SalamRoot app(AppLanguage language, String page) => SalamRoot(
    config: localConfig(8000),
    savedLanguage: language,
    savedSession: page.startsWith(AppRoutes.welcome)
        ? null
        : savedSession(
            role: page == AppRoutes.unsupported ? 'agent' : 'citizen',
          ),
    overrides: [
      ...(FakeReporting()
            ..savedDrafts = draftsOfEveryKind()
            ..myReports = (FakeMyReports()
              ..open = [
                [
                  for (final status in ['submitted', 'resolved', 'in_progress'])
                    myReport(status, status: status),
                ],
              ]
              ..finished = [
                [myReport('closed', status: 'closed')],
              ]))
          .overrides,
      // The Name page is for new users only.
      if (page == AppRoutes.name)
        sessionProvider.overrideWithBuild(
          (ref, notifier) => SignedIn(savedSession().user, asksName: true),
        ),
      // The Code page needs a number that waits for its code.
      signInProvider.overrideWithBuild(
        (ref, notifier) => SignIn(
          phone: '+22222111222',
          nextCodeAt: clock.now().add(const Duration(minutes: 1)),
        ),
      ),
    ],
  );

  for (final page in pages.keys) {
    testWidgets('$page can be read above the Android buttons', (tester) async {
      usePhoneView(tester, const Size(320, 640), textScale: 2);
      await tester.pumpWidget(app(AppLanguage.fr, page));
      await openPage(tester, page);

      await scrollToEnd(tester);
      expectTextAboveAndroidButtons(tester);
    });
  }

  for (final language in AppLanguage.values) {
    for (final MapEntry(key: page, value: height) in pages.entries) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('${language.name} $page, text × $textScale', (
          tester,
        ) async {
          usePhoneView(tester, Size(320, height), textScale: textScale);
          await tester.pumpWidget(app(language, page));
          await openPage(tester, page);

          final pageContext = tester.element(find.byType(SafeArea).first);
          expect(
            MediaQuery.textScalerOf(pageContext).scale(10),
            10 * textScale,
            reason: 'The page follows the text size of the phone.',
          );
          expect(tester.takeException(), isNull, reason: 'Nothing is cut.');
          expect(
            Directionality.of(pageContext),
            language == AppLanguage.ar ? TextDirection.rtl : TextDirection.ltr,
          );
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          // The colors do not depend on the language. The test font has no
          // Arabic letters: it draws thin boxes that this check cannot measure.
          if (language != AppLanguage.ar) {
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
        });
      }
    }
  }

  for (final language in AppLanguage.values) {
    for (final page in [
      AppRoutes.home,
      AppRoutes.reports,
      AppRoutes.notifications,
    ]) {
      testWidgets('${language.name} $page without internet', (tester) async {
        usePhoneView(tester, const Size(320, 640), textScale: 2);
        final date = DateTime(2026, 12, 31, 14, 5);
        final fake = FakeReporting()
          ..savedDrafts = draftsOfEveryKind()
          ..nearbyFailure = const NetworkFailure()
          ..myReports = (FakeMyReports()
            ..savedAt = date
            ..open = [
              [myReport('1')],
            ])
          ..notifications = (FakeNotifications()
            ..savedAt = date
            ..add(newsJson('1')));
        await tester.pumpWidget(
          SalamRoot(
            config: localConfig(8000),
            savedLanguage: language,
            savedSession: savedSession(),
            overrides: fake.overrides,
          ),
        );
        await openPage(tester, page);
        fake.network.add(false);
        await tester.pumpAndSettle();

        // The other pages have no bottom bar.
        final isTab = page != AppRoutes.notifications;
        expect(
          find.byIcon(Icons.cloud_off_outlined),
          isTab ? findsOneWidget : findsNothing,
        );
        if (page != AppRoutes.home) {
          expect(find.byIcon(Icons.wifi_off), findsOneWidget);
        }
        expect(tester.takeException(), isNull, reason: 'Nothing is cut.');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        if (language != AppLanguage.ar) {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
      });
    }
  }
}
