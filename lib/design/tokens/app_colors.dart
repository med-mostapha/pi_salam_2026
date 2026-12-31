import 'dart:ui';

/// The colors of the design system.
abstract final class AppColors {
  /// Primary button and selected item, always under [asphalt].
  ///
  /// Too light to be seen alone on [white].
  static const lime = Color(0xFFC5E963);

  /// Cards and secondary buttons.
  static const cream = Color(0xFFF8FCED);

  /// Pages and fields.
  static const white = Color(0xFFFFFFFF);

  /// Text, icons and focused borders.
  static const asphalt = Color(0xFF191919);

  /// Secondary text and field borders.
  static const gray = Color(0xFF686868);

  /// Finished reports and success.
  static const resolved = Color(0xFF18794E);

  /// Reports in progress and warnings. A fill only, under [asphalt].
  static const pending = Color(0xFFF3B43F);

  /// Errors, danger and emergencies.
  static const critical = Color(0xFFC93636);

  static const disabledFill = Color(0xFFE4E4E4);
  static const destructiveFill = Color(0xFFF5DADA);
  static const divider = Color(0xFFDDDDDD);
}
