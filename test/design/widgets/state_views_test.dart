import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/state_views.dart';

import '../../support/pump_component.dart';

void main() {
  void nothing() {}

  testWidgets('loading: a placeholder that screen readers announce', (
    tester,
  ) async {
    await pumpComponent(tester, const LoadingCards());

    expect(
      tester.getSemantics(find.byType(LoadingCards)),
      isSemantics(label: 'Loading…', isLiveRegion: true),
    );
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('loading: still when the phone asks for less motion', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpComponent(tester, const LoadingCards());
    await tester.pumpAndSettle();

    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('empty: one sentence and one action', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      MessageView(
        icon: Icons.inbox_outlined,
        message: 'No reports yet.',
        action: SalamButton.primary(label: 'Report', onPressed: () => taps++),
      ),
    );

    expect(find.text('No reports yet.'), findsOneWidget);
    await tester.tap(find.text('Report'));
    expect(taps, 1);
  });

  testWidgets('error: says what happened and tries again', (tester) async {
    var retries = 0;
    await pumpComponent(
      tester,
      ErrorView(error: const NetworkFailure(), onRetry: () => retries++),
    );

    expect(find.textContaining('cannot be reached'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    expect(retries, 1);
  });

  const dates = {
    'en': 'Dec 31, 2026 14:05',
    'fr': '31 déc. 2026 14:05',
    'ar': '31 ديسمبر 2026 14:05',
  };
  for (final MapEntry(key: language, value: date) in dates.entries) {
    testWidgets('$language: offline, with the date of the copy', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        OfflineBanner(savedAt: DateTime(2026, 12, 31, 14, 5)),
        language: language,
      );

      final text = tester.widget<Text>(find.byType(Text)).data!;
      // Arabic dates hold marks that only set the direction.
      expect(text.replaceAll('\u200f', ''), contains(date));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  for (final language in ['en', 'fr', 'ar']) {
    testWidgets('$language: an error fits a small phone with large text', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = const Size(320, 480);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpComponent(
        tester,
        ErrorView(error: const NetworkFailure(), onRetry: nothing),
        language: language,
      );

      expect(tester.takeException(), isNull);
    });
  }
}
