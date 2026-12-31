import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_sizes.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';

/// The status bar and the bar with the Android buttons. The design has no dark
/// version, so they stay light when the phone is in dark mode.
const appSystemBars = SystemUiOverlayStyle(
  statusBarColor: AppColors.white,
  statusBarBrightness: Brightness.light,
  statusBarIconBrightness: Brightness.dark,
  systemNavigationBarColor: AppColors.white,
  systemNavigationBarIconBrightness: Brightness.dark,
  // Android 15 and later ignores the color above, and draws a dark bar behind
  // these dark buttons. Without that bar, the page itself is behind them.
  systemNavigationBarContrastEnforced: false,
);

/// Material draws many small parts in `primary` on a white page. It is asphalt,
/// because lime is too light there. Lime is the color of the containers.
const _colors = ColorScheme(
  brightness: Brightness.light,
  primary: AppColors.asphalt,
  onPrimary: AppColors.white,
  primaryContainer: AppColors.lime,
  onPrimaryContainer: AppColors.asphalt,
  secondary: AppColors.asphalt,
  onSecondary: AppColors.white,
  secondaryContainer: AppColors.lime,
  onSecondaryContainer: AppColors.asphalt,
  error: AppColors.critical,
  onError: AppColors.white,
  errorContainer: AppColors.destructiveFill,
  onErrorContainer: AppColors.asphalt,
  surface: AppColors.white,
  onSurface: AppColors.asphalt,
  onSurfaceVariant: AppColors.gray,
  surfaceContainerLowest: AppColors.white,
  surfaceContainerLow: AppColors.cream,
  surfaceContainer: AppColors.cream,
  surfaceContainerHigh: AppColors.cream,
  surfaceContainerHighest: AppColors.cream,
  outline: AppColors.gray,
  outlineVariant: AppColors.divider,
  inverseSurface: AppColors.asphalt,
  onInverseSurface: AppColors.white,
  inversePrimary: AppColors.lime,
);

/// The look of every Material widget, built from the tokens.
ThemeData appTheme({required bool isArabic}) {
  final text = AppTypography.textTheme(isArabic: isArabic);
  // Flutter rounds the height of a line of text up.
  final lineHeight = (text.body.fontSize! * text.body.height!).ceil();

  return ThemeData(
    colorScheme: _colors,
    textTheme: text,
    appBarTheme: AppBarThemeData(
      centerTitle: false,
      scrolledUnderElevation: 0,
      titleTextStyle: text.title.copyWith(color: AppColors.asphalt),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: AppSizes.border,
      space: AppSizes.border,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style:
          FilledButton.styleFrom(
            backgroundColor: AppColors.lime,
            foregroundColor: AppColors.asphalt,
            disabledBackgroundColor: AppColors.disabledFill,
            disabledForegroundColor: AppColors.asphalt,
            textStyle: text.label,
            minimumSize: const Size(AppSizes.control, AppSizes.control),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space24,
              vertical: AppSpacing.space12,
            ),
            shape: const RoundedRectangleBorder(borderRadius: AppRadius.button),
          ).copyWith(
            side: const WidgetStateProperty<BorderSide?>.fromMap({
              WidgetState.focused: BorderSide(
                color: AppColors.asphalt,
                width: AppSizes.focusBorder,
              ),
            }),
          ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.white,
      // Makes a field of one line exactly as high as a button.
      contentPadding: EdgeInsets.symmetric(
        horizontal: AppSpacing.space16,
        vertical: (AppSizes.control - lineHeight) / 2,
      ),
      hintStyle: text.body.copyWith(color: AppColors.gray),
      errorStyle: text.body.copyWith(color: AppColors.critical),
      enabledBorder: _fieldBorder(AppColors.gray, AppSizes.border),
      focusedBorder: _fieldBorder(AppColors.asphalt, AppSizes.focusBorder),
      errorBorder: _fieldBorder(AppColors.critical, AppSizes.focusBorder),
      focusedErrorBorder: _fieldBorder(
        AppColors.critical,
        AppSizes.focusBorder,
      ),
    ),
    tabBarTheme: TabBarThemeData(
      labelStyle: text.label,
      unselectedLabelStyle: text.body,
      labelColor: AppColors.asphalt,
      unselectedLabelColor: AppColors.gray,
      indicatorColor: AppColors.asphalt,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: AppColors.divider,
    ),
    listTileTheme: ListTileThemeData(
      titleTextStyle: text.body.copyWith(color: AppColors.asphalt),
      subtitleTextStyle: text.body.copyWith(color: AppColors.gray),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.white,
      showDragHandle: true,
      dragHandleColor: AppColors.gray,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.panel),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.panel),
      titleTextStyle: text.title.copyWith(color: AppColors.asphalt),
      contentTextStyle: text.body.copyWith(color: AppColors.asphalt),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.field),
    ),
  );
}

OutlineInputBorder _fieldBorder(Color color, double width) =>
    OutlineInputBorder(
      borderRadius: AppRadius.field,
      borderSide: BorderSide(color: color, width: width),
    );
