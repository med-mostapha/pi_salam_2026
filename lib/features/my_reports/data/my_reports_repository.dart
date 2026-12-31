import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/features/my_reports/data/my_report.dart';

/// Some of the reports, the newest first.
typedef ReportsPage = ({List<MyReport> reports, bool hasMore});

/// The reports that the user sent. Every method throws an [ApiFailure] when it
/// fails.
class MyReportsRepository {
  const MyReportsRepository(this._client);

  final Dio _client;

  /// The first [page] is 1. A page after the last one is a [NotFoundFailure].
  Future<ReportsPage> readPage({
    required bool isOpen,
    required int page,
  }) => callApi(() async {
    final response = await _client.get<Object?>(
      ApiPaths.reports,
      queryParameters: {'is_open': isOpen, 'page': page},
    );
    return switch (response.data) {
      {'next': final String? next, 'results': final List<Object?> results} => (
        reports: results.map(MyReport.fromJson).toList(),
        hasMore: next != null,
      ),
      _ => throw const FormatException('The answer is not a page.'),
    };
  });

  /// A report of someone else is a [NotFoundFailure].
  Future<MyReportDetail> read(String id) => callApi(() async {
    final response = await _client.get<Object?>(ApiPaths.report(id));
    return MyReportDetail.fromJson(response.data);
  });
}

final myReportsRepositoryProvider = Provider<MyReportsRepository>(
  (ref) => MyReportsRepository(ref.watch(apiClientProvider)),
);
