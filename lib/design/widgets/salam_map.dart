import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Loads the images of the map. Tests replace it, to stay off the internet.
final mapTilesProvider = Provider<TileProvider Function()>(
  // A server that refuses the app answers with a picture of its message. It
  // must not look like a map.
  (ref) =>
      () => NetworkTileProvider(attemptDecodeOfHttpErrorResponses: false),
);

/// The map, with the names of its authors.
class SalamMap extends ConsumerStatefulWidget {
  const SalamMap({
    required this.controller,
    required this.center,
    required this.zoom,
    this.onMoved,
    this.canMove = true,
    super.key,
  });

  /// Close enough to see on which side of a street the pin is.
  static const closeZoom = 17.0;

  /// The largest zoom of OpenStreetMap.
  static const _maxZoom = 19.0;
  static const _minZoom = 5.0;

  /// Tells the map server which app is asking. OpenStreetMap refuses an app
  /// that does not say it.
  static const _appId = 'mr.salam.app';

  final MapController controller;

  /// Where the map opens. The [controller] moves it later.
  final LatLng center;
  final double zoom;

  /// The user, and not the app, moved the map to this center.
  final ValueChanged<LatLng>? onMoved;

  /// False for a map that only shows a place, inside a page that scrolls.
  final bool canMove;

  @override
  ConsumerState<SalamMap> createState() => _SalamMapState();
}

class _SalamMapState extends ConsumerState<SalamMap> {
  /// Kept through the builds, because it holds a connection. The map closes it.
  late final _tiles = ref.read(mapTilesProvider)();

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // One name for the map and its gestures, for screen readers.
      MergeSemantics(
        child: Semantics(
          label: AppLocalizations.of(context).mapLabel,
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
                if (hasGesture) widget.onMoved?.call(camera.center);
              },
            ),
            children: [
              TileLayer(
                urlTemplate: ref.watch(appConfigProvider).mapTileUrl,
                tileProvider: _tiles,
                userAgentPackageName: SalamMap._appId,
              ),
            ],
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
              AppLocalizations.of(context).mapAuthors,
              style: Theme.of(context).textTheme.caption,
            ),
          ),
        ),
      ),
    ],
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
