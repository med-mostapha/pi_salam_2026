import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/widgets/salam_button.dart';

import '../../support/pump_component.dart';

void main() {
  Material surface(WidgetTester tester) => tester.widget(
    find.descendant(
      of: find.byType(FilledButton),
      matching: find.byType(Material),
    ),
  );
  BorderSide border(WidgetTester tester) =>
      (surface(tester).shape! as RoundedRectangleBorder).side;

  void nothing() {}

  final variants = <String, (SalamButton, Color)>{
    'primary': (
      SalamButton.primary(label: 'Send', onPressed: nothing),
      AppColors.lime,
    ),
    'secondary': (
      SalamButton.secondary(label: 'Save', onPressed: nothing),
      AppColors.cream,
    ),
    'destructive': (
      SalamButton.destructive(
        label: 'Delete',
        icon: Icons.delete_outline,
        onPressed: nothing,
      ),
      AppColors.destructiveFill,
    ),
    'disabled': (
      const SalamButton.primary(label: 'Send', onPressed: null),
      AppColors.disabledFill,
    ),
  };
  for (final MapEntry(key: name, value: (button, color)) in variants.entries) {
    testWidgets('$name: color, height and readable text', (tester) async {
      await pumpComponent(tester, button);

      expect(surface(tester).color, color);
      expect(tester.getSize(find.byType(FilledButton)).height, 56);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  testWidgets('a secondary button has a visible border', (tester) async {
    await pumpComponent(tester, variants['secondary']!.$1);

    expect(border(tester).color, AppColors.gray);
  });

  testWidgets('the focus is visible', (tester) async {
    for (final name in ['primary', 'secondary', 'destructive']) {
      await pumpComponent(tester, variants[name]!.$1);
      Focus.of(tester.element(find.byType(Text))).requestFocus();
      await tester.pumpAndSettle();

      expect(border(tester).color, AppColors.asphalt, reason: name);
      expect(border(tester).width, 2, reason: name);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a press is reported', (tester) async {
    var presses = 0;
    await pumpComponent(
      tester,
      SalamButton.primary(label: 'Send', onPressed: () => presses++),
    );

    await tester.tap(find.text('Send'));
    expect(presses, 1);
  });

  testWidgets('a disabled button is announced as disabled', (tester) async {
    await pumpComponent(tester, variants['disabled']!.$1);

    expect(
      tester.getSemantics(find.byType(FilledButton)),
      isSemantics(label: 'Send', isButton: true, isEnabled: false),
    );
  });

  testWidgets('a loading button says so and ignores presses', (tester) async {
    var presses = 0;
    await pumpComponent(
      tester,
      SalamButton.primary(
        label: 'Send',
        isLoading: true,
        onPressed: () => presses++,
      ),
    );

    await tester.tap(find.text('Send'));
    expect(presses, 0);
    expect(surface(tester).color, AppColors.lime);
    expect(
      tester.getSemantics(find.byType(FilledButton)),
      isSemantics(label: 'Loading…\nSend', isButton: true, isEnabled: false),
    );
  });
}
