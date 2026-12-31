import 'package:material_ui/material_ui.dart';

/// The type scale of the design system.
abstract final class AppTypography {
  static const _latinLineHeight = 1.35;

  /// Arabic letters and their marks need more room than Latin ones.
  static const _arabicLineHeight = 1.6;

  /// Gives every text style of Material one of the sizes of the scale.
  static TextTheme textTheme({required bool isArabic}) {
    TextStyle style(double size, FontWeight weight) => TextStyle(
      fontFamily: 'Arimo',
      fontFamilyFallback: const ['NotoSansArabic'],
      fontSize: size,
      fontWeight: weight,
      height: isArabic ? _arabicLineHeight : _latinLineHeight,
      leadingDistribution: TextLeadingDistribution.even,
      // Material adds some, which would separate the joined Arabic letters.
      letterSpacing: 0,
    );

    final display = style(48, FontWeight.bold);
    final heading = style(32, FontWeight.bold);
    final title = style(24, FontWeight.bold);
    final label = style(16, FontWeight.bold);
    final body = style(16, FontWeight.normal);
    final caption = style(12, FontWeight.normal);

    return TextTheme(
      displayLarge: display,
      displayMedium: display,
      displaySmall: display,
      headlineLarge: heading,
      headlineMedium: heading,
      headlineSmall: heading,
      titleLarge: title,
      titleMedium: label,
      titleSmall: label,
      bodyLarge: body,
      bodyMedium: body,
      bodySmall: caption,
      labelLarge: label,
      labelMedium: caption,
      labelSmall: caption,
    );
  }
}

/// The styles under the names of the design system.
extension AppTextStyles on TextTheme {
  TextStyle get display => displayLarge!;
  TextStyle get heading => headlineLarge!;
  TextStyle get title => titleLarge!;

  /// Buttons and small titles.
  TextStyle get label => labelLarge!;
  TextStyle get body => bodyLarge!;
  TextStyle get caption => bodySmall!;

  /// The selected tab.
  TextStyle get captionStrong => caption.copyWith(fontWeight: FontWeight.bold);
}
