import 'package:material_ui/material_ui.dart';

/// The icon of a category, from its code on the server. A category that was
/// added on the server after this version of the app has a general icon.
IconData categoryIcon(String code) => switch (code) {
  'pothole' => Icons.trip_origin,
  'road-collapse' => Icons.landslide_outlined,
  'flooded-road' => Icons.flood_outlined,
  'sand-on-road' => Icons.grain,
  'damaged-sign' => Icons.signpost_outlined,
  'broken-light' => Icons.lightbulb_outline,
  'obstacle' => Icons.block_outlined,
  'water-leak' => Icons.water_drop_outlined,
  _ => Icons.report_problem_outlined,
};
