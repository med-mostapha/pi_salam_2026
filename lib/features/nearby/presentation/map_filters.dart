import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/salam_fields.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/nearby/application/nearby_reports.dart';
import 'package:salam/features/reporting/application/categories.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// Chooses which reports the map shows.
class MapFilters extends ConsumerStatefulWidget {
  const MapFilters({super.key});

  @override
  ConsumerState<MapFilters> createState() => _MapFiltersState();
}

class _MapFiltersState extends ConsumerState<MapFilters> {
  static final _provider = nearbyReportsProvider(NearbyPage.map);

  /// The server gives only open reports here.
  static const _statuses = [
    ReportStatus.submitted,
    ReportStatus.verified,
    ReportStatus.assigned,
    ReportStatus.inProgress,
  ];

  /// Why the categories could not be read.
  ApiFailure? _failure;

  Future<void> _chooseCategory() async {
    final l10n = AppLocalizations.of(context);
    final language = AppLanguage.of(context);
    if (ref.read(categoriesProvider).hasError) {
      ref.invalidate(categoriesProvider);
    }
    final List<Category> categories;
    try {
      categories = await ref.read(categoriesProvider.future);
    } on ApiFailure catch (failure) {
      if (mounted) setState(() => _failure = failure);
      return;
    }
    if (!mounted) return;
    setState(() => _failure = null);

    const all = '';
    final view = ref.read(_provider);
    final code = await showOptions(
      context,
      title: l10n.fieldCategory,
      options: {
        all: l10n.filterAll,
        for (final category in categories)
          category.code: category.name(language),
      },
      selected: view.category?.code ?? all,
    );
    if (code == null || !mounted) return;
    await ref
        .read(_provider.notifier)
        .filter(
          category: categories.where((one) => one.code == code).firstOrNull,
          status: ref.read(_provider).status,
        );
  }

  Future<void> _chooseStatus() async {
    final l10n = AppLocalizations.of(context);
    // Never a status of the list, so it can stand for all of them.
    const all = ReportStatus.unknown;
    final status = await showOptions(
      context,
      title: l10n.filterStatus,
      options: {
        all: l10n.filterAll,
        for (final status in _statuses) status: l10n.statusName(status),
      },
      selected: ref.read(_provider).status ?? all,
    );
    if (status == null || !mounted) return;
    await ref
        .read(_provider.notifier)
        .filter(
          category: ref.read(_provider).category,
          status: status == all ? null : status,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (category, status) = ref.watch(
      _provider.select((view) => (view.category, view.status)),
    );
    // Read early, so that the list opens at once.
    ref.watch(categoriesProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space16,
            vertical: AppSpacing.space8,
          ),
          child: Row(
            spacing: AppSpacing.space8,
            children: [
              _FilterButton(
                name: l10n.fieldCategory,
                value: category?.name(AppLanguage.of(context)),
                onPressed: _chooseCategory,
              ),
              _FilterButton(
                name: l10n.filterStatus,
                value: status == null ? null : l10n.statusName(status),
                onPressed: _chooseStatus,
              ),
            ],
          ),
        ),
        if (_failure case final failure?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space16,
              0,
              AppSpacing.space16,
              AppSpacing.space8,
            ),
            child: Notice.error(l10n.failure(failure)),
          ),
      ],
    );
  }
}

/// Shows the name of a filter, then its value once there is one.
class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.name,
    required this.value,
    required this.onPressed,
  });

  final String name;
  final String? value;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      label: value == null ? null : name,
      child: Material(
        color: value == null ? AppColors.cream : AppColors.lime,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.button,
          side: BorderSide(color: AppColors.gray),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSpacing.space48),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.space16,
                end: AppSpacing.space8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.space4,
                children: [
                  Text(value ?? name),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
