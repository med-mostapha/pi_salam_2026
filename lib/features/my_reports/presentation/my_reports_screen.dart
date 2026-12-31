import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/my_reports/application/my_reports.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/presentation/report_card.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The reports that the user sent.
class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({required this.onOpen, super.key});

  final ValueChanged<MyReport> onOpen;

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
              Tab(text: l10n.reportsActive),
              Tab(text: l10n.reportsFinished),
            ],
          ),
        ),
        body: SafeArea(
          child: TabBarView(
            children: [
              for (final isOpen in [true, false])
                _Reports(isOpen: isOpen, onOpen: onOpen),
            ],
          ),
        ),
      ),
    );
  }
}

class _Reports extends ConsumerWidget {
  const _Reports({required this.isOpen, required this.onOpen});

  final bool isOpen;
  final ValueChanged<MyReport> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        AsyncValue(value: final list?) => _List(
          list,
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
  const _List(this.list, {required this.isOpen, required this.onOpen});

  final MyReportsList list;
  final bool isOpen;
  final ValueChanged<MyReport> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reports = list.reports;

    return ListView.separated(
      key: PageStorageKey(isOpen),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.space16),
      itemCount: reports.length + (list.hasMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space12),
      itemBuilder: (_, index) => index < reports.length
          ? ReportCard(reports[index], onTap: () => onOpen(reports[index]))
          : _More(
              key: ValueKey(list.nextPage),
              onVisible: ref.read(myReportsProvider(isOpen).notifier).readMore,
            ),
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
