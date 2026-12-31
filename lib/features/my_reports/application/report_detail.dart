import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';

/// The last report that was read on its own. The lists can be older, and
/// compare themselves with it.
class LatestReport extends Notifier<MyReport?> {
  @override
  MyReport? build() => null;

  void announce(MyReport report) => state = report;
}

final latestReportProvider = NotifierProvider<LatestReport, MyReport?>(
  LatestReport.new,
);

/// One report of the user, by its id.
final reportDetailProvider = FutureProvider.autoDispose
    .family<MyReportDetail, String>((ref, id) async {
      final detail = await ref.watch(myReportsRepositoryProvider).read(id);
      if (ref.mounted) {
        ref.read(latestReportProvider.notifier).announce(detail.report);
      }
      return detail;
    });
