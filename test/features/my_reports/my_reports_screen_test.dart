import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';
import 'package:salam/features/my_reports/presentation/my_reports_screen.dart';
import 'package:salam/features/my_reports/presentation/report_card.dart';

import '../../support/auth_data.dart';
import '../../support/fake_my_reports.dart';
import '../../support/fake_reporting.dart';
import '../../support/pump_component.dart';

void main() {
  late FakeMyReports fake;
  late List<String> opened;
  setUp(() {
    fake = FakeMyReports();
    opened = [];
  });

  Future<void> open(WidgetTester tester) => pumpComponent(
    tester,
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        ...FakeReporting().overrides,
        myReportsRepositoryProvider.overrideWithValue(fake),
        sessionProvider.overrideWithBuild(
          (ref, _) => SignedIn(savedSession().user),
        ),
      ],
      child: MyReportsScreen(onOpen: (report) => opened.add(report.id)),
    ),
  );

  testWidgets('separates the active and the finished reports', (tester) async {
    fake
      ..open = [
        [myReport('1')],
      ]
      ..finished = [
        [myReport('2', status: 'closed')],
      ];
    await open(tester);
    await tester.pumpAndSettle();
    expect(find.text('Received'), findsOneWidget);
    expect(find.text('Resolved'), findsNothing);
    expect(fake.calls, ['open 1'], reason: 'The other tab waits.');

    await tester.tap(find.text('Finished'));
    await tester.pumpAndSettle();
    expect(find.text('Resolved'), findsOneWidget);
    await tester.tap(find.byType(ReportCard));
    expect(opened, ['2']);
  });

  testWidgets('reads more at the end of the list', (tester) async {
    fake.open = [
      [for (var i = 0; i < 20; i++) myReport('$i')],
      [myReport('last')],
    ];
    await open(tester);
    await tester.pump();
    expect(fake.calls, ['open 1']);

    await tester.scrollUntilVisible(
      find.byWidgetPredicate((w) => w is ReportCard && w.report.id == 'last'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    expect(fake.calls, ['open 1', 'open 2']);
  });

  testWidgets('pulling the list down reads it again', (tester) async {
    fake.open = [
      [myReport('1')],
    ];
    await open(tester);
    await tester.pumpAndSettle();
    await tester.fling(find.byType(ReportCard), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(fake.calls, ['open 1', 'open 1']);
  });

  testWidgets('shows that it loads, then why it failed', (tester) async {
    fake
      ..pause = Completer()
      ..failure = const NetworkFailure();
    await open(tester);
    await tester.pump();
    expect(find.byType(LoadingCards), findsOneWidget);

    fake.pause!.complete();
    await tester.pumpAndSettle();
    expect(find.textContaining('cannot be reached'), findsOneWidget);

    fake
      ..failure = null
      ..open = [
        [myReport('1')],
      ];
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byType(ReportCard), findsOneWidget);
  });
}
