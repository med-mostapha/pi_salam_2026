import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';

/// A photo of the draft, cut to fill its place.
class ReportPhoto extends StatelessWidget {
  const ReportPhoto(this.photo, {super.key});

  /// Enough pixels for half of the width of a phone.
  static const _pixels = 640;

  final String photo;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.card,
    child: ColoredBox(
      color: AppColors.disabledFill,
      child: Image.file(
        File(photo),
        fit: BoxFit.cover,
        cacheWidth: _pixels,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) =>
            const Icon(Icons.broken_image_outlined, color: AppColors.gray),
      ),
    ),
  );
}
