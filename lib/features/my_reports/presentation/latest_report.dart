import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/section_title.dart';
import 'package:salam/features/my_reports/application/my_reports.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/presentation/report_card.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The newest report of the user, open or finished. Null while it is unknown.
final latestReportOfMineProvider = Provider<MyReport?>((ref) {
  final lists = [
    for (final isOpen in [true, false]) ref.watch(myReportsProvider(isOpen)),
  ];
  // With one list missing, the other could show an older report as the latest.
  if (lists.any((list) => list.value == null)) return null;
  final newest = [for (final list in lists) ?list.value!.reports.firstOrNull]
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return newest.firstOrNull;
});

/// Takes no place without a report. The Reports tab explains why.
class LatestReport extends ConsumerWidget {
  const LatestReport({required this.onOpen, super.key});

  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final report = ref.watch(latestReportOfMineProvider);
    if (report == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space12,
        children: [
          SectionTitle(AppLocalizations.of(context).homeLatest),
          ReportCard(report, onTap: () => onOpen(report.id)),
        ],
      ),
    );
  }
}
