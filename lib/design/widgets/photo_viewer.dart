import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Shows [photos] from the server one at a time, on the whole screen. Two
/// fingers make them larger.
void showPhotos(BuildContext context, List<String> photos, {int first = 0}) =>
    unawaited(
      Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => _PhotoViewer(photos, first: first),
        ),
      ),
    );

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer(this.photos, {required this.first});

  final List<String> photos;
  final int first;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  static const _maxScale = 4.0;

  late final _pages = PageController(initialPage: widget.first);
  final _zoom = TransformationController();
  late var _current = widget.first;
  var _isLarge = false;

  @override
  void initState() {
    super.initState();
    _zoom.addListener(() {
      final isLarge = _zoom.value.getMaxScaleOnAxis() > 1.01;
      if (isLarge != _isLarge) setState(() => _isLarge = isLarge);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final styles = Theme.of(context).textTheme;
    final count = widget.photos.length;

    return Scaffold(
      backgroundColor: AppColors.asphalt,
      appBar: AppBar(
        backgroundColor: AppColors.asphalt,
        foregroundColor: AppColors.white,
        title: Text(
          l10n.photoNumber(_current + 1, count),
          style: styles.title.copyWith(color: AppColors.white),
        ),
      ),
      body: SafeArea(
        child: PageView.builder(
          controller: _pages,
          // A finger then moves inside the large photo.
          physics: _isLarge ? const NeverScrollableScrollPhysics() : null,
          itemCount: count,
          onPageChanged: (page) {
            _zoom.value = Matrix4.identity();
            setState(() => _current = page);
          },
          itemBuilder: (_, index) => InteractiveViewer(
            transformationController: index == _current ? _zoom : null,
            maxScale: _maxScale,
            child: Center(
              child: Image.network(
                widget.photos[index],
                semanticLabel: l10n.photoNumber(index + 1, count),
                loadingBuilder: (_, photo, progress) => progress == null
                    ? photo
                    : const CircularProgressIndicator(color: AppColors.white),
                errorBuilder: (_, _, _) => Text(
                  l10n.photoMissing,
                  style: styles.body.copyWith(color: AppColors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
