import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/widgets/salam_fields.dart';

import '../../support/phone_view.dart';
import '../../support/pump_component.dart';

void main() {
  void nothing() {}

  for (final language in ['fr', 'ar']) {
    testWidgets('$language: a field is as high as a button', (tester) async {
      await pumpComponent(
        tester,
        ListView(
          children: [
            const SalamTextField(label: 'A'),
            SalamSelectField(label: 'B', value: 'C', onTap: nothing),
            SalamSelectField(label: 'D', hint: 'E', onTap: nothing),
          ],
        ),
        language: language,
      );

      for (final element in find.byType(InputDecorator).evaluate()) {
        expect(element.size!.height, 56);
      }
    });
  }

  group('text field', () {
    testWidgets('has a name for screen readers and gives the text', (
      tester,
    ) async {
      String? typed;
      await pumpComponent(
        tester,
        SalamTextField(label: 'Description', onChanged: (text) => typed = text),
      );

      expect(
        tester.getSemantics(find.byType(EditableText)),
        isSemantics(label: 'Description', isTextField: true),
      );
      await tester.enterText(find.byType(TextField), 'Deep hole');
      expect(typed, 'Deep hole');
    });

    testWidgets('shows an error with an icon, a border and a readable text', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        const SalamTextField(label: 'Phone', error: 'Check the number.'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Check the number.'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      final decoration = tester
          .widget<InputDecorator>(find.byType(InputDecorator))
          .decoration;
      expect(decoration.errorBorder!.borderSide.color, AppColors.critical);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });

  group('select field', () {
    testWidgets('is announced as a button with its value', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        SalamSelectField(
          label: 'Category',
          value: 'Pothole',
          onTap: () => taps++,
        ),
      );

      expect(
        tester.getSemantics(find.byType(InkWell)),
        isSemantics(
          label: 'Category\nPothole',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.text('Pothole'));
      expect(taps, 1);
    });

    testWidgets('shows that it is pressed', (tester) async {
      await pumpComponent(
        tester,
        SalamSelectField(label: 'A', value: 'B', onTap: nothing),
      );
      bool isMarked() =>
          tester.widget<InputDecorator>(find.byType(InputDecorator)).isHovering;

      final finger = await tester.startGesture(
        tester.getCenter(find.text('B')),
      );
      await tester.pumpAndSettle();
      expect(isMarked(), isTrue);

      await finger.up();
      await tester.pumpAndSettle();
      expect(isMarked(), isFalse);
    });

    testWidgets('puts its arrow at the end of the line', (tester) async {
      for (final (language, isAtRight) in [('en', true), ('ar', false)]) {
        await pumpComponent(
          tester,
          SalamSelectField(label: 'A', value: 'B', onTap: nothing),
          language: language,
        );

        final arrow = tester.getCenter(find.byIcon(Icons.expand_more)).dx;
        final middle = tester.getCenter(find.byType(SalamSelectField)).dx;
        expect(arrow > middle, isAtRight, reason: language);
      }
    });
  });

  testWidgets('the sheet marks the current option and gives the new one', (
    tester,
  ) async {
    usePhoneView(tester, const Size(360, 720));
    String? choice;
    await pumpComponent(
      tester,
      Builder(
        builder: (context) => SalamSelectField(
          label: 'Language',
          onTap: () => unawaited(
            showOptions(
              context,
              title: 'Choose',
              options: const {'fr': 'Français', 'ar': 'العربية'},
              selected: 'fr',
            ).then((value) => choice = value),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(SalamSelectField));
    await tester.pumpAndSettle();
    expect(find.text('Choose'), findsOneWidget);
    expect(
      find.descendant(
        of: find.widgetWithText(ListTile, 'Français'),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.check), findsOneWidget);
    expectTextAboveAndroidButtons(tester);

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(choice, 'ar');
    expect(find.text('Choose'), findsNothing);
  });
}
