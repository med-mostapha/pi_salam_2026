import 'package:flutter_test/flutter_test.dart';
import 'package:salam/design/theme/app_theme.dart';
import 'package:salam/design/tokens/app_colors.dart';

void main() {
  final colors = appTheme(isArabic: false).colorScheme;

  test('Material uses no color from outside the tokens', () {
    const tokens = [
      AppColors.lime,
      AppColors.cream,
      AppColors.white,
      AppColors.asphalt,
      AppColors.gray,
      AppColors.critical,
      AppColors.destructiveFill,
      AppColors.divider,
    ];
    final roles = {
      'primary': colors.primary,
      'onPrimary': colors.onPrimary,
      'primaryContainer': colors.primaryContainer,
      'onPrimaryContainer': colors.onPrimaryContainer,
      'secondary': colors.secondary,
      'onSecondary': colors.onSecondary,
      'secondaryContainer': colors.secondaryContainer,
      'onSecondaryContainer': colors.onSecondaryContainer,
      'tertiary': colors.tertiary,
      'onTertiary': colors.onTertiary,
      'tertiaryContainer': colors.tertiaryContainer,
      'onTertiaryContainer': colors.onTertiaryContainer,
      'error': colors.error,
      'onError': colors.onError,
      'errorContainer': colors.errorContainer,
      'onErrorContainer': colors.onErrorContainer,
      'surface': colors.surface,
      'onSurface': colors.onSurface,
      'onSurfaceVariant': colors.onSurfaceVariant,
      'surfaceDim': colors.surfaceDim,
      'surfaceBright': colors.surfaceBright,
      'surfaceContainerLowest': colors.surfaceContainerLowest,
      'surfaceContainerLow': colors.surfaceContainerLow,
      'surfaceContainer': colors.surfaceContainer,
      'surfaceContainerHigh': colors.surfaceContainerHigh,
      'surfaceContainerHighest': colors.surfaceContainerHighest,
      'outline': colors.outline,
      'outlineVariant': colors.outlineVariant,
      'inverseSurface': colors.inverseSurface,
      'onInverseSurface': colors.onInverseSurface,
      'inversePrimary': colors.inversePrimary,
    };

    for (final MapEntry(key: role, value: color) in roles.entries) {
      expect(tokens, contains(color), reason: role);
    }
  });
}
