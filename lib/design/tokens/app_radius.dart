import 'package:flutter/painting.dart';

/// The rounded corners of the design system.
abstract final class AppRadius {
  static const field = BorderRadius.all(Radius.circular(12));
  static const card = BorderRadius.all(Radius.circular(16));

  /// Sheets and dialogs.
  static const panel = BorderRadius.all(Radius.circular(20));
  static const button = BorderRadius.all(Radius.circular(28));
}
