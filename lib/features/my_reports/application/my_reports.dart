import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/paging/paged.dart';
import 'package:salam/features/auth/application/session_controller.dart';
import 'package:salam/features/drafts/application/sending_queue.dart';
import 'package:salam/features/my_reports/application/report_detail.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';
import 'package:salam/features/reporting/application/report_flow.dart';

/// The reports of the user that are open, or those that are finished.
class MyReports extends PagedNotifier<MyReport> {
  MyReports({required this.isOpen});

  final bool isOpen;

  @override
  Future<Paged<MyReport>> build() async {
    // Another person has other reports.
    final user = ref.watch(citizenIdProvider);
    ref.listen(reportFlowProvider.select((flow) => flow.end), (_, end) {
      if (end is ReportSent) ref.invalidateSelf();
    });
    ref.listen(sendingQueueProvider.select((queue) => queue.sent), (_, sent) {
      if (sent != null) ref.invalidateSelf();
    });
    ref.listen(latestReportProvider, (_, report) {
      if (report != null) _compare(report);
    });
    return user == null ? const Paged.empty() : readFirst();
  }

  @override
  Future<PageOf<MyReport>> readPage(int page) => ref
      .read(myReportsRepositoryProvider)
      .readPage(isOpen: isOpen, page: page);

  @override
  String idOf(MyReport item) => item.id;

  /// Reads the list again when it says something else than [fresh].
  void _compare(MyReport fresh) {
    final known = state.value?.items
        .where((report) => report.id == fresh.id)
        .firstOrNull;
    if (known != null && known.status != fresh.status) ref.invalidateSelf();
  }
}

/// By whether the reports are open.
final myReportsProvider =
    AsyncNotifierProvider.family<MyReports, Paged<MyReport>, bool>(
      (isOpen) => MyReports(isOpen: isOpen),
    );
