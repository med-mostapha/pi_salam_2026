import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';

/// A photo from the server, cut to fill its place.
class ServerPhoto extends StatelessWidget {
  const ServerPhoto(
    this.address, {
    this.label,
    this.pixels = 1080,
    this.fallback = Icons.broken_image_outlined,
    super.key,
  });

  /// For the small square of a list.
  const ServerPhoto.small(this.address, {required this.fallback, super.key})
    : label = null,
      pixels = 320;

  /// Without one, only [fallback] is shown.
  final String? address;

  /// Read aloud. Without one, screen readers skip the photo.
  final String? label;

  /// The width to keep in memory. The default is enough for the whole width of
  /// a phone.
  final int pixels;

  /// Shown when there is no photo.
  final IconData fallback;

  @override
  Widget build(BuildContext context) {
    final icon = Icon(fallback, color: AppColors.gray);

    return ClipRRect(
      borderRadius: AppRadius.field,
      child: ColoredBox(
        color: AppColors.disabledFill,
        child: switch (address) {
          null => icon,
          final address => Image.network(
            address,
            fit: BoxFit.cover,
            cacheWidth: pixels,
            semanticLabel: label,
            excludeFromSemantics: label == null,
            errorBuilder: (_, _, _) => icon,
          ),
        },
      ),
    );
  }
}
