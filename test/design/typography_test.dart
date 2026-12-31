import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_typography.dart';

void main() {
  for (final isArabic in [false, true]) {
    final textTheme = AppTypography.textTheme(isArabic: isArabic);
    final styles = [
      textTheme.displayLarge,
      textTheme.displayMedium,
      textTheme.displaySmall,
      textTheme.headlineLarge,
      textTheme.headlineMedium,
      textTheme.headlineSmall,
      textTheme.titleLarge,
      textTheme.titleMedium,
      textTheme.titleSmall,
      textTheme.bodyLarge,
      textTheme.bodyMedium,
      textTheme.bodySmall,
      textTheme.labelLarge,
      textTheme.labelMedium,
      textTheme.labelSmall,
    ];

    test('every Material style follows the scale, Arabic: $isArabic', () {
      for (final style in styles) {
        expect(style!.fontFamily, 'Arimo');
        expect(style.fontFamilyFallback, ['NotoSansArabic']);
        expect(style.fontSize, isIn([48, 32, 24, 16, 12]));
        expect(style.fontWeight, isIn([FontWeight.normal, FontWeight.bold]));
        expect(style.letterSpacing, 0);
      }
    });
  }

  test('Arabic lines are higher', () {
    final latin = AppTypography.textTheme(isArabic: false);
    final arabic = AppTypography.textTheme(isArabic: true);

    expect(arabic.body.height, greaterThan(latin.body.height!));
    expect(arabic.heading.height, greaterThan(latin.heading.height!));
  });
}
