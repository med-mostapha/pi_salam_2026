import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';
import 'package:salam/features/notifications/data/app_notification.dart';

/// Gives the report of the user that [AppNotification.reportId] is about, or
/// null when there is none any more.
///
/// When their report was joined to another one, the server writes about that
/// one and refuses to show it. Throws an [ApiFailure].
Future<String?> findMyReport(WidgetRef ref, AppNotification news) async {
  final reports = ref.read(myReportsRepositoryProvider);
  try {
    await reports.read(news.reportId);
    return news.reportId;
  } on NotFoundFailure {
    return reports.findJoinedTo(news.reportId);
  }
}
