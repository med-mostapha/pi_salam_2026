import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Height of the bar with the three Android buttons, in dp.
const androidButtonsHeight = 48.0;

/// Imitates a phone screen, with [size] in dp and with its two system bars.
void usePhoneView(WidgetTester tester, Size size, {double textScale = 1}) {
  const bars = FakeViewPadding(top: 37, bottom: androidButtonsHeight);
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size
    ..padding = bars
    ..viewPadding = bars;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Checks that no visible text is behind the Android buttons.
void expectTextAboveAndroidButtons(WidgetTester tester) {
  final limit = tester.view.physicalSize.height - androidButtonsHeight;
  for (final element in find.byType(Text).evaluate()) {
    final box = element.renderObject! as RenderBox;
    expect(
      box.localToGlobal(Offset(0, box.size.height)).dy,
      lessThanOrEqualTo(limit),
      reason: 'Behind the Android buttons: ${element.widget}',
    );
  }
}

/// Scrolls the page, if it can scroll, exactly to its end. A long list only
/// estimates its length until its end is visible.
Future<void> scrollToEnd(WidgetTester tester) async {
  final scrollables = find.byType(Scrollable);
  if (scrollables.evaluate().isEmpty) return;

  final position = tester.state<ScrollableState>(scrollables.first).position;
  for (var i = 0; i < 50; i++) {
    if (position.pixels == position.maxScrollExtent) return;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
  }
  fail('The end of the page was not reached.');
}
