import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/features/nearby/application/nearby_reports.dart';
import 'package:salam/features/nearby/data/nearby_report.dart';
import 'package:salam/features/nearby/presentation/nearby_details.dart';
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

class _Sheet extends ConsumerWidget {
  const _Sheet(this.page, this.opened);

  final NearbyPage page;

  /// The report as it was when the sheet opened.
  final NearbyReport opened;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final report =
        ref
            .watch(nearbyReportsProvider(page).select((view) => view.found))
            ?.where((one) => one.id == opened.id)
            .firstOrNull ??
        opened;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.space16,
      children: [
        NearbyDetails(report),
        if (report.isMine)
          SalamButton.primary(
            label: l10n.actionFollowReport,
            onPressed: () => Navigator.pop(context, true),
          ),
      ],
    );
  }
}
