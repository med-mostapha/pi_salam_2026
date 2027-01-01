import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/paging/paged.dart';
import 'package:salam/features/my_reports/data/my_report.dart';

/// The reports that the user sent. Every method throws an [ApiFailure] when it
/// fails.
class MyReportsRepository {
  const MyReportsRepository(this._client);

  /// The limit of the server.
  static const _largestPage = 100;

  final Dio _client;

  /// The newest first. The first [page] is 1. A page after the last one is a [NotFoundFailure].
  Future<PageOf<MyReport>> readPage({
    required bool isOpen,
    required int page,
  }) => callApi(() async {
    final response = await _client.get<Object?>(
      ApiPaths.reports,
      queryParameters: {'is_open': isOpen, 'page': page},
    );
    return switch (response.data) {
      {'next': final String? next, 'results': final List<Object?> results} => (
        items: results.map(MyReport.fromJson).toList(),
        hasMore: next != null,
      ),
      _ => throw const FormatException('The answer is not a page.'),
    };
  });

  /// The newest report of the user that was joined to the report [mainId], or
  /// null when there is none.
  Future<String?> findJoinedTo(String mainId) => callApi(() async {
    for (var page = 1; ; page++) {
      final response = await _client.get<Object?>(
        ApiPaths.reports,
        queryParameters: {
          'is_duplicate': true,
          'page_size': _largestPage,
          'page': page,
        },
      );
      final data = response.data;
      if (data is! Map || data['results'] is! List) {
        throw const FormatException('The answer is not a page.');
      }
      for (final report in data['results'] as List<Object?>) {
        if (report
            case {'id': final String id, 'duplicate_of': final String main}
            when main == mainId) {
          return id;
        }
      }
      if (data['next'] == null) return null;
    }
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
