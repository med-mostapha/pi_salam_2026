import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/design/tokens/app_colors.dart';

/// The contrast ratio of WCAG 2.
double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  test('the calculation gives the known limits', () {
    const black = Color(0xFF000000);
    const white = Color(0xFFFFFFFF);

    expect(contrast(black, white), closeTo(21, 0.01));
    expect(contrast(white, white), 1);
  });

  const text = {
    'asphalt on lime': (AppColors.asphalt, AppColors.lime),
    'asphalt on cream': (AppColors.asphalt, AppColors.cream),
    'asphalt on white': (AppColors.asphalt, AppColors.white),
    'asphalt on pending': (AppColors.asphalt, AppColors.pending),
    'asphalt on disabledFill': (AppColors.asphalt, AppColors.disabledFill),
    'asphalt on destructiveFill': (
      AppColors.asphalt,
      AppColors.destructiveFill,
    ),
    'gray on white': (AppColors.gray, AppColors.white),
    'gray on cream': (AppColors.gray, AppColors.cream),
    'resolved on white': (AppColors.resolved, AppColors.white),
    'resolved on cream': (AppColors.resolved, AppColors.cream),
    'critical on white': (AppColors.critical, AppColors.white),
    'critical on cream': (AppColors.critical, AppColors.cream),
    'white on asphalt': (AppColors.white, AppColors.asphalt),
    'white on gray': (AppColors.white, AppColors.gray),
    'white on resolved': (AppColors.white, AppColors.resolved),
    'white on critical': (AppColors.white, AppColors.critical),
  };
  for (final MapEntry(key: name, value: (foreground, background))
      in text.entries) {
    test('$name is readable', () {
      expect(contrast(foreground, background), greaterThanOrEqualTo(4.5));
    });
  }

  const borders = {
    'gray': AppColors.gray,
    'asphalt': AppColors.asphalt,
    'critical': AppColors.critical,
  };
  for (final MapEntry(key: name, value: color) in borders.entries) {
    test('a $name border is visible on white', () {
      expect(contrast(color, AppColors.white), greaterThanOrEqualTo(3));
    });
  }
}
