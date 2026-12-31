import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/utils/dates.dart';
import 'package:salam/core/utils/written_text.dart';
import 'package:salam/design/tokens/app_colors.dart';
import 'package:salam/design/tokens/app_spacing.dart';
import 'package:salam/design/tokens/app_typography.dart';
import 'package:salam/design/widgets/category_icon.dart';
import 'package:salam/design/widgets/form_page.dart';
import 'package:salam/design/widgets/photo_viewer.dart';
import 'package:salam/design/widgets/place_map.dart';
import 'package:salam/design/widgets/server_photo.dart';
import 'package:salam/design/widgets/state_views.dart';
import 'package:salam/design/widgets/status_badge.dart';
import 'package:salam/features/my_reports/application/report_detail.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/presentation/report_timeline.dart';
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
          // The server counts only the confirmations of this report, not those of
          // the main one. The number would be wrong, so it is not shown.
          if (report.isGrouped) Notice.info(l10n.reportGroupedText),
          if (detail.isSentBack) Notice.info(l10n.reportSentBack),
          if (detail.after.isNotEmpty)
            _Photos(title: l10n.reportPhotosAfter, photos: detail.after),
          if (detail.before.isNotEmpty)
            _Photos(title: l10n.reportPhotosBefore, photos: detail.before),
          Text(writtenText(report.description)),
          PlaceMap(report.point, label: l10n.submitMap),
          if (report.landmark.isNotEmpty)
            _Fact(
              name: l10n.reportLandmark,
              value: writtenText(report.landmark),
            ),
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.space16,
            children: [
              _SectionTitle(l10n.reportTimeline),
              ReportTimeline(detail.timeline),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small photos. A tap shows them on the whole screen.
class _Photos extends StatelessWidget {
  const _Photos({required this.title, required this.photos});

  static const _perRow = 3;
  static const _pixels = 480;

  final String title;
  final List<String> photos;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.space12,
      children: [
        _SectionTitle(title),
        GridView.count(
          crossAxisCount: _perRow,
          mainAxisSpacing: AppSpacing.space8,
          crossAxisSpacing: AppSpacing.space8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (index, photo) in photos.indexed)
              Semantics(
                button: true,
                label: '$title. ${l10n.photoNumber(index + 1, photos.length)}',
                child: GestureDetector(
                  onTap: () => showPhotos(context, photos, first: index),
                  child: ServerPhoto(photo, pixels: _pixels),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.label),
  );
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
          SelectionArea(
            child: Text(
              value,
              textDirection: TextDirection.ltr,
              style: styles.label,
            ),
          )
        else
          Text(value),
      ],
    );
  }
}
