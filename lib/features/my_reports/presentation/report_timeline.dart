import 'package:material_ui/material_ui.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/core/utils/written_text.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// What happened to a report, the oldest first.
class ReportTimeline extends StatelessWidget {
  const ReportTimeline(this.events, {super.key});

  final List<ReportEvent> events;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (index, event) in events.indexed)
        _Step(event, isLast: index == events.length - 1),
    ],
  );
}

class _Step extends StatelessWidget {
  const _Step(this.event, {required this.isLast});

  /// The width of the line between two steps.
  static const _line = 2.0;

  final ReportEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final styles = Theme.of(context).textTheme;
    final (icon, title) = switch (event.type) {
      ReportEventType.created => (Icons.send_outlined, l10n.eventCreated),
      ReportEventType.verified => (Icons.verified_outlined, l10n.eventVerified),
      ReportEventType.rejected => (Icons.block_outlined, l10n.eventRejected),
      ReportEventType.assigned => (Icons.groups_outlined, l10n.eventAssigned),
      ReportEventType.started => (
        Icons.construction_outlined,
        l10n.eventStarted,
      ),
      ReportEventType.resolved => (
        Icons.fact_check_outlined,
        l10n.eventResolved,
      ),
      ReportEventType.closed => (Icons.check_circle_outline, l10n.eventClosed),
      ReportEventType.grouped => (Icons.link, l10n.eventGrouped),
      ReportEventType.unknown => (Icons.circle_outlined, l10n.eventUnknown),
    };
    // The others are for the staff: the name of a team, the reference of a
    // report that the user cannot open, or something unknown.
    final note = switch (event.type) {
      _ when event.note.isEmpty => null,
      ReportEventType.rejected => l10n.eventReason(writtenText(event.note)),
      ReportEventType.verified ||
      ReportEventType.resolved ||
      ReportEventType.closed => writtenText(event.note),
      _ => null,
    };

    return MergeSemantics(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.space12,
          children: [
            Column(
              spacing: AppSpacing.space4,
              children: [
                Icon(icon),
                if (!isLast)
                  const Expanded(
                    child: SizedBox(
                      width: _line,
                      child: ColoredBox(color: AppColors.divider),
                    ),
                  ),
              ],
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  bottom: isLast ? 0 : AppSpacing.space24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title),
                    if (note != null) Text(note, style: styles.label),
                    Text(
                      formatDateTime(
                        event.createdAt.toLocal(),
                        AppLanguage.of(context).name,
                      ),
                      style: styles.caption.copyWith(color: AppColors.gray),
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
}
