import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/my_reports/application/report_detail.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';
import 'package:salam/features/reporting/application/report_flow.dart';

/// The reports read so far.
class MyReportsList {
  const MyReportsList({
    required this.reports,
    required this.hasMore,
    this.nextPage = 2,
    this.moreFailure,
  });

  final List<MyReport> reports;
  final bool hasMore;
  final int nextPage;

  /// Why the next page is missing.
  final ApiFailure? moreFailure;
}

/// The reports of the user that are open, or those that are finished.
class MyReports extends AsyncNotifier<MyReportsList> {
  MyReports({required this.isOpen});

  final bool isOpen;
  var _isReadingMore = false;

  MyReportsRepository get _repository => ref.read(myReportsRepositoryProvider);

  @override
  Future<MyReportsList> build() async {
    // Another person has other reports.
    final user = ref.watch(
      sessionProvider.select(
        (session) => session is SignedIn ? session.user.id : null,
      ),
    );
    ref.listen(reportFlowProvider.select((flow) => flow.end), (_, end) {
      if (end is ReportSent) ref.invalidateSelf();
    });
    ref.listen(latestReportProvider, (_, report) {
      if (report != null) _compare(report);
    });
    if (user == null) return const MyReportsList(reports: [], hasMore: false);

    final page = await _repository.readPage(isOpen: isOpen, page: 1);
    return MyReportsList(reports: page.reports, hasMore: page.hasMore);
  }

  /// Adds the next page.
  Future<void> readMore() async {
    final list = state.value;
    if (list == null || !list.hasMore || _isReadingMore) return;
    _isReadingMore = true;
    MyReportsList longer;
    try {
      final page = await _repository.readPage(
        isOpen: isOpen,
        page: list.nextPage,
      );
      // A new report moves the others one place down, so the last one of a page
      // can come again at the top of the next.
      final known = {for (final report in list.reports) report.id};
      longer = MyReportsList(
        reports: [
          ...list.reports,
          for (final report in page.reports)
            if (!known.contains(report.id)) report,
        ],
        hasMore: page.hasMore,
        nextPage: list.nextPage + 1,
      );
    } on NotFoundFailure {
      // The list has become shorter meanwhile.
      longer = MyReportsList(reports: list.reports, hasMore: false);
    } on ApiFailure catch (failure) {
      longer = MyReportsList(
        reports: list.reports,
        hasMore: true,
        nextPage: list.nextPage,
        moreFailure: failure,
      );
    } finally {
      _isReadingMore = false;
    }
    // The list may have been read again meanwhile.
    if (ref.mounted && identical(state.value, list)) state = AsyncData(longer);
  }

  /// Reads the list again when it says something else than [fresh].
  void _compare(MyReport fresh) {
    final known = state.value?.reports
        .where((report) => report.id == fresh.id)
        .firstOrNull;
    if (known != null && known.status != fresh.status) ref.invalidateSelf();
  }
}

/// By whether the reports are open.
final myReportsProvider =
    AsyncNotifierProvider.family<MyReports, MyReportsList, bool>(
      (isOpen) => MyReports(isOpen: isOpen),
    );
