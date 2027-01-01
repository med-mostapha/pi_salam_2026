import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/widgets/paged_list_view.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/my_reports/application/my_reports.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/presentation/report_card.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The reports that the user sent.
class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({
    required this.onOpen,
    required this.onReport,
    required this.drafts,
    super.key,
  });

  final ValueChanged<MyReport> onOpen;

  /// Starts a new report.
  final VoidCallback onReport;

  /// The reports that are still on the phone.
  final Widget drafts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.reportsTitle),
          bottom: TabBar(
            tabs: [
              for (final name in [
                l10n.reportsActive,
                l10n.reportsFinished,
                l10n.draftsTitle,
              ])
                // Very large text gets a little smaller instead of being cut.
                Tab(
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
                ),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              for (final isOpen in [true, false])
                _Reports(isOpen: isOpen, onOpen: onOpen, onReport: onReport),
              drafts,
            ],
          ),
        ),
      ),
    );
  }
}

class _Reports extends ConsumerWidget {
  const _Reports({
    required this.isOpen,
    required this.onOpen,
    required this.onReport,
  });

  final bool isOpen;
  final ValueChanged<MyReport> onOpen;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = myReportsProvider(isOpen);

    return PagedListView(
      ref.watch(provider),
      name: 'reports $isOpen',
      onRefresh: () => ref.refresh(provider.future),
      onMore: ref.read(provider.notifier).readMore,
      oldText: l10n.reportsMayBeOld,
      empty: isOpen
          ? MessageView(
              icon: Icons.add_road_outlined,
              message: l10n.reportsNoneActive,
              action: SalamButton.primary(
                label: l10n.actionNewReport,
                onPressed: onReport,
              ),
            )
          : MessageView(
              icon: Icons.task_alt_outlined,
              message: l10n.reportsNoneFinished,
            ),
      itemBuilder: (report) => ReportCard(report, onTap: () => onOpen(report)),
    );
  }
}
