import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_button.dart';
import 'package:salam/design/widgets/section_title.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/my_reports/application/my_reports.dart';
import 'package:salam/features/my_reports/presentation/latest_report.dart';
import 'package:salam/features/nearby/application/nearby_reports.dart';
import 'package:salam/features/nearby/presentation/location_problem_view.dart';
import 'package:salam/features/nearby/presentation/nearby_card.dart';
import 'package:salam/features/nearby/presentation/nearby_sheet.dart';
import 'package:salam/features/notifications/application/notifications.dart';
import 'package:salam/features/notifications/application/unread_count.dart';
import 'package:salam/features/reporting/data/location_service.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

/// The first page: report a problem, and see what is already reported.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({
    required this.onReport,
    required this.onOpenMine,
    this.actions = const [],
    this.sections = const [],
    super.key,
  });

  /// Starts a new report.
  final VoidCallback onReport;

  /// Opens the report of the user with this id.
  final ValueChanged<String> onOpenMine;

  /// Go in the top bar.
  final List<Widget> actions;

  /// Go below the Report button.
  final List<Widget> sections;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static final _provider = nearbyReportsProvider(NearbyPage.home);

  @override
  void initState() {
    super.initState();
    // Not while the page is being built. The user did not ask for anything yet,
    // so the phone does not ask for a permission.
    Future.microtask(() => _search(mayAsk: false));
  }

  Future<void> _search({required bool mayAsk}) async {
    if (!mounted) return;
    final controller = ref.read(_provider.notifier);
    final place = await controller.locate(mayAsk: mayAsk);
    if (place == null || !mounted) return;
    await controller.search((center: place, radius: NearbyReports.maxRadius));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final view = ref.watch(_provider);
    final reports = view.reports;
    final count = view.problem == null ? reports.length : 0;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle), actions: widget.actions),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.asphalt,
          onRefresh: () {
            ref
              ..invalidate(myReportsProvider)
              ..invalidate(notificationsProvider)
              ..invalidate(unreadCountProvider);
            return _search(mayAsk: false);
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(AppSpacing.space16),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.space16,
                    children: [
                      Text(
                        l10n.tagline,
                        style: Theme.of(context).textTheme.title,
                      ),
                      SalamButton.primary(
                        label: l10n.actionNewReport,
                        icon: Icons.photo_camera_outlined,
                        onPressed: widget.onReport,
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space16,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...widget.sections,
                      LatestReport(onOpen: widget.onOpenMine),
                      SectionTitle(l10n.homeNearby),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: _Notes(
                  view,
                  onLocate: () => _search(mayAsk: true),
                  onRetry: ref.read(_provider.notifier).refresh,
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space16,
                  0,
                  AppSpacing.space16,
                  AppSpacing.space16,
                ),
                sliver: SliverList.separated(
                  itemCount: count,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.space12),
                  itemBuilder: (_, index) => NearbyCard(
                    reports[index],
                    onTap: () => showNearbyReport(
                      context,
                      page: NearbyPage.home,
                      report: reports[index],
                      onOpenMine: widget.onOpenMine,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What there is to know about the list below, or why there is none.
class _Notes extends StatelessWidget {
  const _Notes(this.view, {required this.onLocate, required this.onRetry});

  final NearbyView view;
  final VoidCallback onLocate;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final failure = view.failure;

    if (view.problem case final problem?) {
      return MessageView(
        icon: Icons.location_off_outlined,
        message: switch (problem) {
          LocationProblem.off => l10n.homeLocationOff,
          LocationProblem.denied ||
          LocationProblem.blocked => l10n.homeLocationRefused,
          LocationProblem.notFound => l10n.homeLocationNotFound,
        },
        action: LocationProblemAction(problem, onRetry: onLocate),
      );
    }
    if (view.found == null) {
      return failure == null || view.isSearching
          ? const LoadingCards()
          : ErrorView(error: failure, onRetry: onRetry);
    }
    if (view.found!.isEmpty && failure == null) {
      return MessageView(
        icon: Icons.task_alt_outlined,
        message: l10n.nearbyNone,
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.space16,
        AppSpacing.space12,
        AppSpacing.space16,
        AppSpacing.space12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space12,
        children: [
          if (failure != null)
            Notice.error('${l10n.failure(failure)} ${l10n.reportsMayBeOld}'),
          if (view.isFull)
            Notice.info(l10n.nearbyFull(NearbyReports.maxReports)),
        ],
      ),
    );
  }
}
