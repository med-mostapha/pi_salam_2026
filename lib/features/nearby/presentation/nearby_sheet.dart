import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/features/nearby/application/nearby_reports.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/features/nearby/data/nearby_repository.dart';
import 'package:salam/features/nearby/presentation/nearby_details.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// Shows a report of [page] in a sheet. [onOpenMine] opens the page of a report
/// that belongs to the user.
Future<void> showNearbyReport(
  BuildContext context, {
  required NearbyPage page,
  required NearbyReport report,
  required ValueChanged<String> onOpenMine,
}) async {
  final isOpening = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    // Covers the bottom bar too, so that no tab changes behind the sheet.
    useRootNavigator: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space16,
          0,
          AppSpacing.space16,
          AppSpacing.space24,
        ),
        child: _Sheet(page, report),
      ),
    ),
  );
  if (isOpening ?? false) onOpenMine(report.id);
}

class _Sheet extends ConsumerStatefulWidget {
  const _Sheet(this.page, this.opened);

  final NearbyPage page;

  /// The report as it was when the sheet opened.
  final NearbyReport opened;

  @override
  ConsumerState<_Sheet> createState() => _SheetState();
}

class _SheetState extends ConsumerState<_Sheet> {
  var _isBusy = false;
  String? _error;

  /// Closed, or joined to another report: there is nothing more to do here.
  var _isOver = false;

  /// Confirms [report], or takes the confirmation back.
  Future<void> _change(NearbyReport report) async {
    final l10n = AppLocalizations.of(context);
    final isUndo = report.isConfirmedByMe;
    final repository = ref.read(nearbyRepositoryProvider);
    // The answer counts also after the sheet was closed.
    final changes = ref.read(lastNearbyChangeProvider.notifier);
    setState(() {
      _isBusy = true;
      _error = null;
    });

    String? error;
    var isOver = false;
    try {
      final count = await (isUndo ? repository.withdraw : repository.confirm)(
        report.id,
      );
      changes.announce(
        NearbyChange(report.id, confirmations: count, isConfirmedByMe: !isUndo),
      );
    } on ApiFailure catch (failure) {
      isOver = failure is ConflictFailure || failure is NotFoundFailure;
      error = !isOver
          ? l10n.failure(failure)
          : isUndo
          ? l10n.errorUndo
          : l10n.errorConfirm;
      if (isOver) changes.announce(NearbyChange(report.id));
    }
    if (!mounted) return;
    setState(() {
      _isBusy = false;
      _error = error;
      _isOver = isOver;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final report =
        ref
            .watch(
              nearbyReportsProvider(widget.page).select((view) => view.found),
            )
            ?.where((one) => one.id == widget.opened.id)
            .firstOrNull ??
        widget.opened;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.space16,
      children: [
        NearbyDetails(report),
        if (_error case final error?) Notice.error(error),
        if (report.isMine)
          SalamButton.primary(
            label: l10n.actionFollowReport,
            onPressed: () => Navigator.pop(context, true),
          )
        else if (!_isOver)
          if (report.isConfirmedByMe)
            SalamButton.secondary(
              label: l10n.actionUndo,
              icon: Icons.undo,
              isLoading: _isBusy,
              onPressed: () => _change(report),
            )
          else ...[
            Text(l10n.confirmText),
            SalamButton.primary(
              label: l10n.actionConfirm,
              icon: Icons.check,
              isLoading: _isBusy,
              onPressed: () => _change(report),
            ),
          ],
      ],
    );
  }
}
