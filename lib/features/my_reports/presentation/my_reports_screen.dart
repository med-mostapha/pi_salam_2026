import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/my_reports/application/my_reports.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/presentation/report_card.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The reports that the user sent.
class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({
    required this.onOpen,
    required this.onReport,
    super.key,
  });

  final ValueChanged<MyReport> onOpen;

  /// Starts a new report.
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.reportsTitle),
          bottom: TabBar(
            tabs: [
              for (final name in [l10n.reportsActive, l10n.reportsFinished])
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
    final answer = ref.watch(provider);

    Future<void> refresh() async {
      try {
        ref.invalidate(provider);
        await ref.read(provider.future);
      } on ApiFailure {
        // The page shows it.
      }
    }

    return RefreshIndicator(
      color: AppColors.asphalt,
      onRefresh: refresh,
      child: switch (answer) {
        AsyncValue(value: final list?, hasError: false)
            when list.reports.isEmpty =>
          _FullPage(
            child: isOpen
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
          ),
        AsyncValue(value: final list?) when list.reports.isNotEmpty => _List(
          list,
          // A new attempt is on its way: its circle is enough.
          failure: answer.isLoading ? null : answer.error,
          isOpen: isOpen,
          onOpen: onOpen,
        ),
        AsyncError(:final error) when !answer.isLoading => _FullPage(
          child: ErrorView(error: error, onRetry: refresh),
        ),
        _ => const LoadingCards(),
      },
    );
  }
}

class _List extends ConsumerWidget {
  const _List(
    this.list, {
    required this.failure,
    required this.isOpen,
    required this.onOpen,
  });

  final MyReportsList list;

  /// Why these reports could not be read again.
  final Object? failure;
  final bool isOpen;
  final ValueChanged<MyReport> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final reports = list.reports;
    final failure = this.failure;
    final notices = failure == null ? 0 : 1;

    return ListView.separated(
      key: PageStorageKey(isOpen),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.space16),
      itemCount: notices + reports.length + (list.hasMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space12),
      itemBuilder: (_, index) {
        if (index < notices) {
          return Notice.error(
            '${l10n.failure(failure!)} ${l10n.reportsMayBeOld}',
          );
        }
        if (index - notices < reports.length) {
          final report = reports[index - notices];
          return ReportCard(report, onTap: () => onOpen(report));
        }
        final readMore = ref.read(myReportsProvider(isOpen).notifier).readMore;
        return switch (list.moreFailure) {
          null => _More(key: ValueKey(list.nextPage), onVisible: readMore),
          final failure => _MoreFailed(failure, onRetry: readMore),
        };
      },
    );
  }
}

/// The end of the list, when the server has more. It asks for them as soon as
/// it comes near the screen.
class _More extends StatefulWidget {
  const _More({required this.onVisible, super.key});

  final VoidCallback onVisible;

  @override
  State<_More> createState() => _MoreState();
}

class _MoreState extends State<_More> {
  @override
  void initState() {
    super.initState();
    // Not while the list is being built.
    Future.microtask(widget.onVisible);
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AppSpacing.space16),
    child: Center(
      child: CircularProgressIndicator(
        semanticsLabel: AppLocalizations.of(context).stateLoading,
      ),
    ),
  );
}

class _MoreFailed extends StatefulWidget {
  const _MoreFailed(this.failure, {required this.onRetry});

  final Object failure;
  final Future<void> Function() onRetry;

  @override
  State<_MoreFailed> createState() => _MoreFailedState();
}

class _MoreFailedState extends State<_MoreFailed> {
  var _isBusy = false;

  Future<void> _retry() async {
    setState(() => _isBusy = true);
    await widget.onRetry();
    if (mounted) setState(() => _isBusy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      spacing: AppSpacing.space12,
      children: [
        Notice.error(l10n.failure(widget.failure)),
        SalamButton.secondary(
          label: l10n.actionRetry,
          icon: Icons.refresh,
          isLoading: _isBusy,
          onPressed: _retry,
        ),
      ],
    );
  }
}

/// Fills the page, and can still be pulled down.
class _FullPage extends StatelessWidget {
  const _FullPage({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, page) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(height: page.maxHeight, child: child),
    ),
  );
}
