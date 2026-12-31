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
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/data/location_service.dart';
import 'package:salam/features/reporting/data/report_draft.dart';
import 'package:salam/features/reporting/presentation/flow_failure_text.dart';
import 'package:salam/features/reporting/presentation/step_page.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Step 2: the pin stays in the middle, and the user moves the map under it.
class LocationStep extends ConsumerStatefulWidget {
  const LocationStep({required this.onLeave, super.key});

  final VoidCallback onLeave;

  @override
  ConsumerState<LocationStep> createState() => _LocationStepState();
}

class _LocationStepState extends ConsumerState<LocationStep> {
  /// Nouakchott, where the map opens without a position.
  static const _city = LatLng(18.0866, -15.975);
  static const _cityZoom = 13.0;

  /// In metres. Above it, the phone may show another street.
  static const _goodAccuracy = 50;

  /// The panel scrolls when it needs more, so that the map stays usable with
  /// very large text.
  static const _maxPanelPart = 0.55;

  final _map = MapController();
  late final AppLifecycleListener _lifecycle;
  late final _saved = ref.read(reportFlowProvider).draft.position;
  late var _position = _saved;
  var _mapStatus = MapStatus.loading;
  LocationProblem? _problem;
  var _isSearching = false;
  var _isInSettings = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_isInSettings) return;
        _isInSettings = false;
        unawaited(_locate());
      },
    );
    if (_position == null) unawaited(_locate());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _map.dispose();
    super.dispose();
  }

  Future<void> _locate() async {
    if (_isSearching) return;
    setState(() {
      _isSearching = true;
      _problem = null;
    });

    ReportPosition? position;
    LocationProblem? problem;
    try {
      position = await ref.read(locationServiceProvider).locate();
    } on LocationFailure catch (failure) {
      problem = failure.problem;
    }
    // The user may have placed the pin meanwhile, and knows better.
    if (!mounted || !_isSearching) return;
    setState(() {
      _isSearching = false;
      _problem = problem;
      _position = position ?? _position;
    });
    if (position != null) _map.move(position.point, SalamMap.closeZoom);
  }

  void _onMoved(LatLng center) => setState(() {
    _isSearching = false;
    _problem = null;
    _position = ReportPosition(center);
  });

  /// Whether [_position] can be trusted: the phone found it, or the user saw the
  /// map under the pin. A pin moved over an empty map means nothing.
  bool get _isReliable => switch (_position) {
    null => false,
    final position =>
      position.accuracy > 0 ||
          identical(position, _saved) ||
          _mapStatus == MapStatus.shown,
  };

  bool get _hasNoMap => _mapStatus == MapStatus.missing;

  Future<void> _solve(LocationProblem problem) async {
    switch (problem) {
      case LocationProblem.off || LocationProblem.blocked:
        _isInSettings = true;
        await ref.read(locationServiceProvider).openSettings(problem);
      case LocationProblem.denied || LocationProblem.notFound:
        await _locate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final position = _position;
    final problem = _problem;
    final failure = ref.watch(
      reportFlowProvider.select((flow) => flow.failure),
    );

    return StepScaffold(
      step: ReportStep.location,
      onLeave: widget.onLeave,
      body: LayoutBuilder(
        builder: (context, page) => Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  SalamMap(
                    controller: _map,
                    center: position?.point ?? _city,
                    zoom: position == null ? _cityZoom : SalamMap.closeZoom,
                    onMoved: _onMoved,
                    onStatus: (status) => setState(() => _mapStatus = status),
                  ),
                  if (!_hasNoMap)
                    Align(
                      alignment: AlignmentDirectional.bottomEnd,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space12),
                        child: IconButton.filled(
                          onPressed: _isSearching ? null : _locate,
                          tooltip: l10n.actionMyPosition,
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.asphalt,
                            foregroundColor: AppColors.lime,
                            disabledBackgroundColor: AppColors.disabledFill,
                          ),
                          icon: const Icon(Icons.my_location),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: page.maxHeight * _maxPanelPart,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.space24),
                child: Column(
                  spacing: AppSpacing.space16,
                  children: [
                    StepHeader(
                      step: ReportStep.location,
                      title: l10n.locationTitle,
                      icon: Icons.location_on_outlined,
                    ),
                    if (failure != null)
                      Notice.error(l10n.flowFailure(failure)),
                    Semantics(
                      liveRegion: true,
                      child: _Status(
                        icon: _icon,
                        text: _text(l10n),
                        isSearching: _isSearching,
                      ),
                    ),
                    if (problem != null)
                      SalamButton.secondary(
                        label: switch (problem) {
                          LocationProblem.off ||
                          LocationProblem.blocked => l10n.actionOpenSettings,
                          LocationProblem.denied => l10n.actionAllow,
                          LocationProblem.notFound => l10n.actionRetry,
                        },
                        onPressed: () => _solve(problem),
                      )
                    else if (_hasNoMap && !_isReliable)
                      SalamButton.secondary(
                        label: l10n.actionMyPosition,
                        icon: Icons.my_location,
                        isLoading: _isSearching,
                        onPressed: _locate,
                      ),
                    SalamButton.primary(
                      label: l10n.actionConfirmPlace,
                      onPressed: position == null || !_isReliable
                          ? null
                          : () => ref
                                .read(reportFlowProvider.notifier)
                                .choosePosition(position),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData get _icon => _problem != null
      ? Icons.location_off_outlined
      : (_position?.accuracy ?? 0) > _goodAccuracy
      ? Icons.warning_amber_outlined
      : Icons.location_on_outlined;

  String _text(AppLocalizations l10n) {
    if (_isSearching) return l10n.locationSearching;
    if (_problem case final problem?) {
      return switch (problem) {
        LocationProblem.off =>
          _hasNoMap ? l10n.locationOffNoMap : l10n.locationOff,
        LocationProblem.denied || LocationProblem.blocked =>
          _hasNoMap ? l10n.locationRefusedNoMap : l10n.locationRefused,
        LocationProblem.notFound =>
          _hasNoMap ? l10n.locationNotFoundNoMap : l10n.locationNotFound,
      };
    }
    final accuracy = _position?.accuracy.ceil() ?? 0;
    if (_hasNoMap) {
      if (!_isReliable) return l10n.locationMissing;
      return accuracy == 0
          ? l10n.locationKept
          : l10n.locationWithoutMap(accuracy);
    }
    if (accuracy == 0) return l10n.locationChosen;
    return accuracy > _goodAccuracy
        ? l10n.locationInaccurate(accuracy)
        : l10n.locationFound(accuracy);
  }
}

class _Status extends StatelessWidget {
  const _Status({
    required this.icon,
    required this.text,
    required this.isSearching,
  });

  final IconData icon;
  final String text;
  final bool isSearching;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.space12,
    children: [
      SizedBox.square(
        dimension: AppSpacing.space24,
        child: isSearching ? const CircularProgressIndicator() : Icon(icon),
      ),
      Expanded(child: Text(text)),
    ],
  );
}
