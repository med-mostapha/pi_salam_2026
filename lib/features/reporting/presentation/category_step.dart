import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_radius.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/features/reporting/application/categories.dart';
import 'package:salam/features/reporting/application/report_flow.dart';
import 'package:salam/features/reporting/presentation/flow_failure_text.dart';
import 'package:salam/features/reporting/presentation/step_page.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// The type of the problem. A choice goes straight to the next step.
class CategoryStep extends ConsumerWidget {
  const CategoryStep({required this.onLeave, super.key});

  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final failure = ref.watch(
      reportFlowProvider.select((flow) => flow.failure),
    );

    return StepPage(
      step: ReportStep.category,
      title: l10n.categoryTitle,
      icon: Icons.category_outlined,
      onLeave: onLeave,
      children: [
        if (failure != null) Notice.error(l10n.flowFailure(failure)),
        ...switch (ref.watch(categoriesProvider)) {
          AsyncValue(isLoading: true) => const [LoadingCards()],
          AsyncValue(:final value?) => [
            for (final (title, isRoad) in [
              (l10n.groupRoad, true),
              (l10n.groupOther, false),
            ])
              _Group(
                title: title,
                categories: [
                  for (final category in value)
                    if ((category.group == CategoryGroup.road) == isRoad)
                      category,
                ],
              ),
          ],
          AsyncValue(:final error) => [
            ErrorView(
              error: error!,
              onRetry: () => ref.invalidate(categoriesProvider),
            ),
          ],
        },
      ],
    );
  }
}

class _Group extends ConsumerWidget {
  const _Group({required this.title, required this.categories});

  final String title;
  final List<Category> categories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (categories.isEmpty) return const SizedBox.shrink();
    final selected = ref.watch(
      reportFlowProvider.select((flow) => flow.draft.category?.code),
    );
    final language = AppLanguage.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.space8,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.label),
        ),
        Material(
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadius.card,
            side: BorderSide(color: AppColors.divider),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, category) in categories.indexed) ...[
                if (index > 0) const Divider(),
                ListTile(
                  leading: Icon(categoryIcon(category.code)),
                  title: Text(category.name(language)),
                  selected: category.code == selected,
                  trailing: category.code == selected
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () => ref
                      .read(reportFlowProvider.notifier)
                      .chooseCategory(category),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
