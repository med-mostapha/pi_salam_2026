import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/features/reporting/data/location_service.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The action that solves a [LocationProblem]. After the settings of the phone,
/// it tries again by itself.
class LocationProblemAction extends ConsumerStatefulWidget {
  const LocationProblemAction(this.problem, {required this.onRetry, super.key});

  final LocationProblem problem;

  /// Looks for the position again, and may ask for the permission.
  final VoidCallback onRetry;

  @override
  ConsumerState<LocationProblemAction> createState() =>
      _LocationProblemActionState();
}

class _LocationProblemActionState extends ConsumerState<LocationProblemAction> {
  late final AppLifecycleListener _lifecycle;
  var _isInSettings = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (!_isInSettings) return;
        _isInSettings = false;
        widget.onRetry();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final needsSettings = switch (widget.problem) {
      LocationProblem.off || LocationProblem.blocked => true,
      LocationProblem.denied || LocationProblem.notFound => false,
    };

    return SalamButton.secondary(
      label: needsSettings
          ? l10n.actionOpenSettings
          : widget.problem == LocationProblem.denied
          ? l10n.actionAllow
          : l10n.actionRetry,
      onPressed: () {
        if (!needsSettings) return widget.onRetry();
        _isInSettings = true;
        ref.read(locationServiceProvider).openSettings(widget.problem);
      },
    );
  }
}
