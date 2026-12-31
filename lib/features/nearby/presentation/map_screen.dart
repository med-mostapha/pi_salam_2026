import 'dart:async';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/salam_map.dart';
import 'package:salam/features/nearby/application/nearby_reports.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/features/nearby/presentation/location_problem_view.dart';
import 'package:salam/features/nearby/presentation/map_filters.dart';
import 'package:salam/features/nearby/presentation/nearby_card.dart';
import 'package:salam/features/nearby/presentation/nearby_sheet.dart';
import 'package:salam/features/nearby/presentation/report_pin.dart';
import 'package:salam/features/reporting/data/location_service.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The open reports on a map.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({required this.onOpenMine, super.key});

  /// Opens the report of the user with this id.
  final ValueChanged<String> onOpenMine;

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  static final _provider = nearbyReportsProvider(NearbyPage.map);

  /// Shows a part of the city around the user.
  static const _areaZoom = 14.0;

  final _map = MapController();

  /// Where the phone was found.
  LatLng? _place;

  /// Whether the last search covered the whole map.
  var _isWhole = true;

  /// The images did not come, and a message covers the map.
  var _hasNoMap = false;

  /// Shows the reports as cards instead of pins.
  var _isList = false;

  NearbyReports get _controller => ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    // The map must have its size first.
    WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
  }

  @override
  void dispose() {
    _map.dispose();
    super.dispose();
  }

  /// Goes to the user and searches there. Without a position, it searches where
  /// the map is, unless the user is moving it.
  Future<void> _locate() async {
    final place = await _controller.locate(mayAsk: true);
    if (!mounted || (place == null && ref.read(_provider).hasMoved)) return;
    if (place != null) {
      setState(() => _place = place);
      _map.move(place, _areaZoom);
    }
    await _searchHere();
  }

  Future<void> _searchHere() {
    final camera = _map.camera;
    final (:area, :isWhole) = areaOfMap(
      camera.center,
      camera.visibleBounds.northEast,
    );
    setState(() => _isWhole = isWhole);
    return _controller.search(area);
  }

  void _open(NearbyReport report) => unawaited(
    showNearbyReport(
      context,
      page: NearbyPage.map,
      report: report,
      onOpenMine: widget.onOpenMine,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(_provider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabMap),
        actions: [
          IconButton(
            onPressed: () => setState(() => _isList = !_isList),
            tooltip: _isList ? l10n.actionShowMap : l10n.actionShowList,
            icon: Icon(_isList ? Icons.map_outlined : Icons.list),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const MapFilters(),
            Expanded(
              // The map stays behind the list, at the same place.
              child: IndexedStack(
                sizing: StackFit.expand,
                index: _isList ? 1 : 0,
                children: [
                  Stack(
                    children: [
                      SalamMap(
                        controller: _map,
                        center: SalamMap.city,
                        zoom: SalamMap.cityZoom,
                        label: l10n.mapReportsLabel,
                        onMoved: (_) => _controller.moved(),
                        onStatus: (status) => setState(
                          () => _hasNoMap = status == MapStatus.missing,
                        ),
                        pins: [
                          if (_place case final place?)
                            Marker(
                              point: place,
                              child: const Icon(
                                Icons.my_location,
                                color: AppColors.asphalt,
                              ),
                            ),
                          // The nearest is drawn last, above the others.
                          for (final report in view.reports.reversed)
                            Marker(
                              point: report.point,
                              width: ReportPin.size,
                              height: ReportPin.size,
                              child: ReportPin(
                                report,
                                onTap: () => _open(report),
                              ),
                            ),
                        ],
                      ),
                      if (view.hasMoved && !_hasNoMap)
                        Padding(
                          padding: const EdgeInsets.all(AppSpacing.space12),
                          child: SalamButton.primary(
                            label: l10n.actionSearchArea,
                            icon: Icons.search,
                            onPressed: _searchHere,
                          ),
                        ),
                      if (!_hasNoMap)
                        Align(
                          alignment: AlignmentDirectional.bottomEnd,
                          child: Padding(
                            padding: const EdgeInsets.all(AppSpacing.space12),
                            child: MyPositionButton(
                              onPressed: view.isLocating ? null : _locate,
                            ),
                          ),
                        ),
                    ],
                  ),
                  _Cards(view.reports, onOpen: _open),
                ],
              ),
            ),
            _Panel(
              view,
              isWhole: _isWhole,
              onLocate: _locate,
              onRetry: _controller.refresh,
            ),
          ],
        ),
      ),
    );
  }
}

/// The same reports as on the map, the nearest first.
class _Cards extends StatelessWidget {
  const _Cards(this.reports, {required this.onOpen});

  final List<NearbyReport> reports;
  final ValueChanged<NearbyReport> onOpen;

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.all(AppSpacing.space16),
    itemCount: reports.length,
    separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space12),
    itemBuilder: (_, index) =>
        NearbyCard(reports[index], onTap: () => onOpen(reports[index])),
  );
}

/// Says below the map what it shows.
class _Panel extends StatelessWidget {
  const _Panel(
    this.view, {
    required this.isWhole,
    required this.onLocate,
    required this.onRetry,
  });

  /// It scrolls when it needs more, so that the map stays usable with very
  /// large text.
  static const _maxPart = 0.4;

  final NearbyView view;
  final bool isWhole;
  final VoidCallback onLocate;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = view.failure;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * _maxPart,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.space12,
          children: [
            if (failure != null) ...[
              Notice.error(l10n.failure(failure)),
              SalamButton.secondary(
                label: l10n.actionRetry,
                icon: Icons.refresh,
                isLoading: view.isSearching,
                onPressed: onRetry,
              ),
            ] else
              Semantics(
                liveRegion: true,
                child: Text(
                  view.found == null || view.isSearching
                      ? l10n.mapSearching
                      : l10n.mapCount(view.reports.length),
                ),
              ),
            // One is enough: both have the same answer, a closer map.
            if (view.isFull)
              Notice.info(l10n.mapFull(NearbyReports.maxReports))
            else if (!isWhole)
              Notice.info(l10n.mapTooWide),
            if (view.problem case final problem?) ...[
              Notice.info(switch (problem) {
                LocationProblem.off => l10n.mapLocationOff,
                LocationProblem.denied ||
                LocationProblem.blocked => l10n.mapLocationRefused,
                LocationProblem.notFound => l10n.mapLocationNotFound,
              }),
              LocationProblemAction(problem, onRetry: onLocate),
            ],
          ],
        ),
      ),
    );
  }
}
