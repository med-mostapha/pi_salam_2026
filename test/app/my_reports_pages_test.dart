import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/app/bottom_bar.dart';
import 'package:salam/app/router.dart';
import 'package:salam/app/salam_app.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/data/report_repository.dart';
import 'package:salam/l10n/language.dart';

import '../support/auth_data.dart';
import '../support/fake_my_reports.dart';
import '../support/fake_reporting.dart';
import '../support/fixtures.dart';
import '../support/local_server.dart';
import '../support/report_data.dart';

/// The way to the page of a report, in the whole app.
void main() {
  late FakeMyReports fake;
  setUp(() {
    fake = FakeMyReports()
      ..open = [
        [myReport('1')],
      ]
      ..detail = MyReportDetail.fromJson(reportFixture('verified'));
  });

  Future<void> start(WidgetTester tester, {ReportFlow? flow}) async {
    await tester.pumpWidget(
      SalamRoot(
        config: localConfig(8000),
        savedLanguage: AppLanguage.en,
        savedSession: savedSession(),
        overrides: [
          ...FakeReporting().overrides,
          myReportsRepositoryProvider.overrideWithValue(fake),
          if (flow != null)
            reportFlowProvider.overrideWithBuild((ref, _) => flow),
        ],
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tab(String label) =>
      find.descendant(of: find.byType(BottomBar), matching: find.text(label));

  testWidgets('from the list, and back to the list', (tester) async {
    await start(tester);
    await tester.tap(tab('Reports'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Received'));
    await tester.pumpAndSettle();
    expect(find.textContaining('A deep hole'), findsWidgets);
    expect(find.byType(BottomBar), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('My reports'), findsOneWidget);
  });

  testWidgets('from the receipt, and back to the tabs', (tester) async {
    final report = SentReport.fromJson(sentJson(), isNew: true);
    await start(
      tester,
      flow: ReportFlow(
        draft: ReportDraft.empty(),
        step: ReportStep.submit,
        end: ReportSent(report),
      ),
    );
    await tester.tap(tab('Report'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Follow this report'));
    await tester.pumpAndSettle();
    expect(fake.calls, contains('read ${report.id}'));
    expect(find.textContaining('A deep hole'), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SalamApp)),
    );
    expect(container.read(reportFlowProvider).end, isNull);
    expect(container.read(routerProvider).canPop(), isTrue);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(BottomBar), findsOneWidget);
    expect(find.text('Follow this report'), findsNothing);
  });
}
