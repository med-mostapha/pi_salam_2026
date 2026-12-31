import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Loads the images of the map. Tests replace it, to stay off the internet.
final mapTilesProvider = Provider<TileProvider Function()>(
  // A server that refuses the app answers with a picture of its message. It
  // must not look like a map.
  (ref) =>
      () => NetworkTileProvider(attemptDecodeOfHttpErrorResponses: false),
);

/// Whether the user can see the place in the middle of the map.
enum MapStatus {
  loading,
  shown,

  /// No internet, a refusal, or no answer. The map shows a message instead.
  missing,
}

/// The map, with the names of its authors, under a fixed pin or with [pins].
class SalamMap extends ConsumerStatefulWidget {
  const SalamMap({
    required this.controller,
    required this.center,
    required this.zoom,
    this.onMoved,
    this.onStatus,
    this.canMove = true,
    this.pins,
    this.label,
    super.key,
  });

  /// Nouakchott, where the map opens without a position.
  static const city = LatLng(18.0866, -15.975);
  static const cityZoom = 13.0;

  /// Close enough to see on which side of a street the pin is.
  static const closeZoom = 17.0;

  /// The largest zoom of OpenStreetMap.
  static const _maxZoom = 19.0;
  static const _minZoom = 5.0;
  static const _tileSize = 256;

  /// How long an empty map may stay without an explanation.
  static const _patience = Duration(seconds: 10);

  /// Tells the map server which app is asking. OpenStreetMap refuses an app
  /// that does not say it.
  static const _appId = 'mr.salam.app';

  final MapController controller;

  /// Where the map opens. The [controller] moves it later.
  final LatLng center;
  final double zoom;

  /// The user, and not the app, moved the map to this center.
  final ValueChanged<LatLng>? onMoved;

  final ValueChanged<MapStatus>? onStatus;

  /// False for a map that only shows a place, inside a page that scrolls.
  final bool canMove;

  /// Places on the map, instead of the fixed pin in the middle. Screen readers
  /// skip them, so the page must offer the same as a list.
  final List<Marker>? pins;

  /// Read aloud. The default speaks about the fixed pin.
  final String? label;

  @override
  ConsumerState<SalamMap> createState() => _SalamMapState();
}

class _SalamMapState extends ConsumerState<SalamMap> {
  /// Kept through the builds, because it holds a connection. The map closes it.
  late final _tiles = ref.read(mapTilesProvider)();

  late final AppLifecycleListener _lifecycle;
  final _reload = StreamController<void>.broadcast();
  final _loaded = <TileCoordinates>{};
  final _failed = <TileCoordinates>{};

  late var _center = widget.center;
  late var _zoom = widget.zoom;
  var _status = MapStatus.loading;
  var _isRetrying = false;
  Timer? _patience;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      // Perhaps the user has just turned the internet on.
      onResume: () {
        if (_status == MapStatus.missing) _retry();
      },
    );
    _waitForImage();
  }

  @override
  void dispose() {
    _patience?.cancel();
    _lifecycle.dispose();
    unawaited(_reload.close());
    super.dispose();
  }

  void _waitForImage() => _patience ??= Timer(
    SalamMap._patience,
    () => _setStatus(MapStatus.missing),
  );

  /// The image under the center. The others matter less: one missing corner
  /// does not prevent the user from placing the pin.
  TileCoordinates get _middle {
    final zoom = _zoom.round();
    final point = const Epsg3857().latLngToOffset(_center, zoom.toDouble());
    return TileCoordinates(
      point.dx ~/ SalamMap._tileSize,
      point.dy ~/ SalamMap._tileSize,
      zoom,
    );
  }

  /// Images are announced while the map is being built, so the answer waits for
  /// the end of the frame.
  void _onImage(TileCoordinates image, {required bool isLoaded}) {
    final (into, outOf) = isLoaded ? (_loaded, _failed) : (_failed, _loaded);
    outOf.remove(image);
    if (into.add(image)) _checkSoon();
  }

  void _checkSoon() => WidgetsBinding.instance
    ..addPostFrameCallback((_) => _check())
    ..ensureVisualUpdate();

  void _check() {
    if (!mounted) return;
    final middle = _middle;
    if (_loaded.contains(middle)) {
      _setStatus(MapStatus.shown);
    } else if (_failed.contains(middle)) {
      _setStatus(MapStatus.missing);
    } else {
      // The message stays until there is something better to show.
      if (_status == MapStatus.shown) _setStatus(MapStatus.loading);
      _waitForImage();
    }
  }

  void _setStatus(MapStatus status) {
    _patience?.cancel();
    _patience = null;
    if (status == _status && !_isRetrying) return;
    setState(() {
      _status = status;
      _isRetrying = false;
    });
    widget.onStatus?.call(status);
  }

  void _retry() {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    _failed.clear();
    _reload.add(null);
    _waitForImage();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isMissing = _status == MapStatus.missing;

    return Stack(
      children: [
        // One name for the map and its gestures, for screen readers.
        ExcludeSemantics(
          excluding: isMissing,
          child: MergeSemantics(
            child: Semantics(
              label: widget.label ?? l10n.mapLabel,
              child: FlutterMap(
                mapController: widget.controller,
                options: MapOptions(
                  initialCenter: widget.center,
                  initialZoom: widget.zoom,
                  minZoom: SalamMap._minZoom,
                  maxZoom: SalamMap._maxZoom,
                  backgroundColor: AppColors.disabledFill,
                  interactionOptions: InteractionOptions(
                    flags: widget.canMove
                        ? InteractiveFlag.all & ~InteractiveFlag.rotate
                        : InteractiveFlag.none,
                  ),
                  onPositionChanged: (camera, hasGesture) {
                    _center = camera.center;
                    _zoom = camera.zoom;
                    _checkSoon();
                    if (hasGesture) widget.onMoved?.call(camera.center);
                  },
                ),
                children: [
                  TileLayer(
                    urlTemplate: ref.watch(appConfigProvider).mapTileUrl,
                    tileProvider: _tiles,
                    userAgentPackageName: SalamMap._appId,
                    reset: _reload.stream,
                    evictErrorTileStrategy: EvictErrorTileStrategy.dispose,
                    errorTileCallback: (tile, _, _) =>
                        _onImage(tile.coordinates, isLoaded: false),
                    tileBuilder: (_, image, tile) {
                      if (tile.imageInfo != null && !tile.loadError) {
                        _onImage(tile.coordinates, isLoaded: true);
                      }
                      return image;
                    },
                  ),
                  if (widget.pins case final pins?)
                    ExcludeSemantics(child: MarkerLayer(markers: pins)),
                ],
              ),
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.bottomStart,
          child: ColoredBox(
            color: AppColors.white,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Text(
                l10n.mapAuthors,
                style: Theme.of(context).textTheme.caption,
              ),
            ),
          ),
        ),
        if (widget.pins == null) const CenterPin(),
        if (isMissing)
          Positioned.fill(
            child: ColoredBox(
              color: AppColors.cream,
              child: widget.canMove
                  ? MessageView(
                      icon: Icons.map_outlined,
                      message: l10n.mapMissing,
                      action: SalamButton.secondary(
                        label: l10n.actionRetry,
                        icon: Icons.refresh,
                        isLoading: _isRetrying,
                        onPressed: _retry,
                      ),
                    )
                  : const _SmallMessage(),
            ),
          ),
      ],
    );
  }
}

/// For a small map that only shows a place: there is nothing to do about it.
class _SmallMessage extends StatelessWidget {
  const _SmallMessage();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.space16),
    child: Row(
      spacing: AppSpacing.space12,
      children: [
        const Icon(Icons.map_outlined, color: AppColors.gray),
        Expanded(child: Text(AppLocalizations.of(context).mapMissingSmall)),
      ],
    ),
  );
}

/// Brings the map to the user.
class MyPositionButton extends StatelessWidget {
  const MyPositionButton({required this.onPressed, super.key});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    onPressed: onPressed,
    tooltip: AppLocalizations.of(context).actionMyPosition,
    style: IconButton.styleFrom(
      backgroundColor: AppColors.asphalt,
      foregroundColor: AppColors.lime,
      disabledBackgroundColor: AppColors.disabledFill,
    ),
    icon: const Icon(Icons.my_location),
  );
}

/// The pin in the middle of a map. Its tip is exactly on the center.
class CenterPin extends StatelessWidget {
  const CenterPin({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: Center(
      child: Padding(
        // At this size, the tip is 4 above the bottom of the icon. 40 below the
        // icon puts it on the center.
        padding: EdgeInsets.only(
          bottom: AppSpacing.space32 + AppSpacing.space8,
        ),
        child: Icon(
          Icons.location_on,
          size: AppSpacing.space48,
          color: AppColors.critical,
        ),
      ),
    ),
  );
}
