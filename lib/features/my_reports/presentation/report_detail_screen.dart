import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/my_reports/application/report_detail.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';
import 'package:salam/l10n/language.dart';

/// Everything about one report of the user.
class ReportDetailScreen extends ConsumerWidget {
  const ReportDetailScreen(this.id, {super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final provider = reportDetailProvider(id);
    final answer = ref.watch(provider);

    Future<void> refresh() async {
      try {
        ref.invalidate(provider);
        await ref.read(provider.future);
      } on ApiFailure {
        // The page shows it.
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.reportTitle)),
      body: SafeArea(
        child: switch (answer) {
          AsyncValue(value: final detail?) => RefreshIndicator(
            color: AppColors.asphalt,
            onRefresh: refresh,
            child: _Detail(
              detail,
              failure: answer.isLoading ? null : answer.error,
            ),
          ),
          AsyncError(error: NotFoundFailure()) => MessageView(
            icon: Icons.search_off_outlined,
            message: l10n.reportNotFound,
          ),
          AsyncError(:final error) when !answer.isLoading => ErrorView(
            error: error,
            onRetry: refresh,
          ),
          _ => const LoadingCards(),
        },
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.detail, {required this.failure});

  final MyReportDetail detail;

  /// Why the report could not be read again.
  final Object? failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final styles = Theme.of(context).textTheme;
    final language = AppLanguage.of(context);
    final report = detail.report;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.space24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.space24,
        children: [
          if (failure case final failure?)
            Notice.error('${l10n.failure(failure)} ${l10n.reportMayBeOld}'),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.space12,
            children: [
              Row(
                spacing: AppSpacing.space12,
                children: [
                  Icon(categoryIcon(report.category.code)),
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        report.category.name(language),
                        style: styles.title,
                      ),
                    ),
                  ),
                ],
              ),
              StatusBadge(report.status),
            ],
          ),
          Text(report.description),
          if (report.landmark.isNotEmpty)
            _Fact(name: l10n.reportLandmark, value: report.landmark),
          if (report.peopleInDanger)
            _Fact(name: l10n.fieldDanger, value: l10n.fieldDangerHint),
          _Fact(
            name: l10n.reportSentOn,
            value: formatDateTime(report.createdAt.toLocal(), language.name),
          ),
          _Fact(
            name: l10n.receiptReference,
            value: report.reference,
            isCode: true,
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.name, required this.value, this.isCode = false});

  final String name;
  final String value;

  /// Written from left to right in every language, and can be copied.
  final bool isCode;

  @override
  Widget build(BuildContext context) {
    final styles = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: styles.caption.copyWith(color: AppColors.gray)),
        if (isCode)
          SelectableText(
            value,
            textDirection: TextDirection.ltr,
            style: styles.label,
          )
        else
          Text(value),
      ],
    );
  }
}
