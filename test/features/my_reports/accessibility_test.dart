import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/server_photo.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';
import 'package:salam/l10n/language.dart';

import '../../support/auth_data.dart';
import '../../support/fake_my_reports.dart';
import '../../support/fake_reporting.dart';
import '../../support/fixtures.dart';
import '../../support/local_server.dart';
import '../../support/open_page.dart';
import '../../support/phone_view.dart';

/// Opens the lists and the page of a report, in every state and language, on a
/// small phone, with normal and with very large text.
void main() {
  FakeMyReports detail(String fixture) =>
      FakeMyReports()..detail = MyReportDetail.fromJson(reportFixture(fixture));

  final pages = <String, (String, FakeMyReports Function())>{
    'empty list': (AppRoutes.reports, FakeMyReports.new),
    'failed list': (
      AppRoutes.reports,
      () => FakeMyReports()..failure = const NetworkFailure(),
    ),
    'list without its next page': (
      AppRoutes.reports,
      () => FakeMyReports()
        ..open = [
          [myReport('1')],
        ]
        ..hasBrokenEnd = true,
    ),
    for (final fixture in ['closed', 'rejected', 'sent_back', 'grouped'])
      '$fixture report': (AppRoutes.report('1'), () => detail(fixture)),
    'photo': (AppRoutes.report('1'), () => detail('verified')),
    'unknown report': (
      AppRoutes.report('1'),
      () => FakeMyReports()..failure = const NotFoundFailure(),
    ),
  };

  for (final MapEntry(key: name, value: (route, server)) in pages.entries) {
    for (final language in AppLanguage.values) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('${language.name} $name, text × $textScale', (
          tester,
        ) async {
          usePhoneView(tester, const Size(320, 640), textScale: textScale);
          await tester.pumpWidget(
            SalamRoot(
              config: localConfig(8000),
              savedLanguage: language,
              savedSession: savedSession(),
              overrides: [
                ...FakeReporting().overrides,
                myReportsRepositoryProvider.overrideWithValue(server()),
              ],
            ),
          );
          await openPage(tester, route);
          await tester.pump();
          if (name == 'photo') {
            await tester.ensureVisible(find.byType(ServerPhoto));
            await tester.pump();
            await tester.tap(find.byType(ServerPhoto));
            await tester.pump();
            await tester.pump(const Duration(seconds: 1));
          }

          Future<void> check() async {
            expect(tester.takeException(), isNull, reason: 'Nothing is cut.');
            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            // As in the test of the other pages: no Arabic in the test font.
            if (language != AppLanguage.ar) {
              await expectLater(tester, meetsGuideline(textContrastGuideline));
            }
          }

          await check();
          for (final page
              in find
                  .byWidgetPredicate(
                    (view) => view is SingleChildScrollView || view is ListView,
                  )
                  .evaluate()
                  .toList()) {
            final position = tester
                .state<ScrollableState>(
                  find
                      .descendant(
                        of: find.byWidget(page.widget),
                        matching: find.byType(Scrollable),
                      )
                      .first,
                )
                .position;
            position.jumpTo(position.maxScrollExtent);
          }
          await tester.pump();
          await check();
          expectTextAboveAndroidButtons(tester);
        });
      }
    }
  }
}
