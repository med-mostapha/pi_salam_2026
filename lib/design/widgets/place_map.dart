import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/widgets/salam_map.dart';

/// A small map that only shows [place], inside a page that scrolls.
class PlaceMap extends StatefulWidget {
  const PlaceMap(this.place, {required this.label, super.key});

  final LatLng place;

  /// Read aloud instead of the map.
  final String label;

  @override
  State<PlaceMap> createState() => _PlaceMapState();
}

class _PlaceMapState extends State<PlaceMap> {
  static const _shape = 2.0;

  final _map = MapController();

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: widget.label,
    excludeSemantics: true,
    child: ClipRRect(
      borderRadius: AppRadius.card,
      child: AspectRatio(
        aspectRatio: _shape,
        child: SalamMap(
          controller: _map,
          center: widget.place,
          zoom: SalamMap.closeZoom,
          canMove: false,
        ),
      ),
    ),
  );
}
