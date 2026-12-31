import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/presentation/step_page.dart';

import '../../support/phone_view.dart';
import '../../support/pump_component.dart';

void main() {
  for (final (step, language, text) in [
    (ReportStep.capture, 'en', 'Step 1 of 4'),
    (ReportStep.category, 'fr', 'Étape 1 sur 4'),
    (ReportStep.submit, 'ar', 'الخطوة 4 من 4'),
  ]) {
    testWidgets('$language ${step.name}: "$text"', (tester) async {
      var left = 0;
      await pumpComponent(
        tester,
        StepPage(
          step: step,
          title: 'T',
          icon: Icons.add,
          onLeave: () => left++,
          children: const [],
        ),
        language: language,
      );

      expect(find.text(text), findsOneWidget);
      expect(
        find.byType(BackButton),
        step == ReportStep.capture ? findsNothing : findsOneWidget,
      );
      await tester.tap(find.byIcon(Icons.close));
      expect(left, 1);
    });
  }

  testWidgets('the whole French title fits between the buttons', (
    tester,
  ) async {
    usePhoneView(tester, const Size(320, 640));
    await pumpComponent(
      tester,
      StepPage(
        step: ReportStep.submit,
        title: 'T',
        icon: Icons.add,
        onLeave: () {},
        children: const [],
      ),
      language: 'fr',
    );

    final title = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('Nouveau signalement'),
        matching: find.byType(RichText),
      ),
    );
    expect(title.didExceedMaxLines, isFalse);
    expect(title.size.width, title.getMaxIntrinsicWidth(double.infinity));
  });
}
