import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/features/reporting/data/report_repository.dart';
import 'package:salam/features/reporting/presentation/receipt_page.dart';

import '../../support/pump_component.dart';
import '../../support/report_data.dart';

void main() {
  Future<void> open(
    WidgetTester tester, {
    String? duplicateOf,
    bool isNew = true,
    String language = 'en',
    VoidCallback? onDone,
    VoidCallback? onOpen,
  }) => pumpComponent(
    tester,
    ReceiptPage(
      SentReport.fromJson(sentJson(duplicateOf: duplicateOf), isNew: isNew),
      onDone: onDone ?? () {},
      onOpen: onOpen ?? () {},
    ),
    language: language,
  );

  testWidgets('gives the reference and the status', (tester) async {
    var done = 0;
    await open(tester, onDone: () => done++);

    expect(find.text('BLG-7K2M9QXA'), findsOneWidget);
    expect(find.text('Received'), findsOneWidget);
    expect(find.textContaining('An operator will check it'), findsOneWidget);
    expect(find.textContaining('first try'), findsNothing);
    await tester.tap(find.text('Done'));
    expect(done, 1);
  });

  testWidgets('opens the report', (tester) async {
    var opened = 0;
    await open(tester, onOpen: () => opened++);

    await tester.tap(find.text('Follow this report'));
    expect(opened, 1);
  });

  testWidgets('explains a report that was joined to another', (tester) async {
    await open(tester, duplicateOf: 'report-1');

    expect(find.textContaining('handled together'), findsOneWidget);
    expect(find.text('Verified'), findsOneWidget);
  });

  testWidgets('says when an earlier try had arrived', (tester) async {
    await open(tester, isNew: false);

    expect(find.textContaining('at the first try'), findsOneWidget);
  });

  testWidgets('the reference is read from left to right in Arabic', (
    tester,
  ) async {
    await open(tester, language: 'ar');

    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).textDirection,
      TextDirection.ltr,
    );
  });
}
