import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/paging/paged.dart';
import 'package:salam/core/storage/copies.dart';
import 'package:salam/features/auth/application/my_copies.dart';
import 'package:salam/features/my_reports/data/my_report.dart';

/// The reports that the user sent. Every method throws an [ApiFailure] when it
/// fails.
class MyReportsRepository {
  MyReportsRepository(this._client, {Copies? copies})
    : _copies = copies ?? Copies.none();

  /// The limit of the server.
  static const _largestPage = 100;

  final Dio _client;
  final Copies _copies;

  /// The newest first. The first [page] is 1. A page after the last
  /// one is a [NotFoundFailure]. Without the server, the first page can be a
  /// copy.
  Future<PageOf<MyReport>> readPage({required bool isOpen, required int page}) {
    Future<Object?> ask() async {
      final response = await _client.get<Object?>(
        ApiPaths.reports,
        queryParameters: {'is_open': isOpen, 'page': page},
      );
      return response.data;
    }

    PageOf<MyReport> parse(Object? json, DateTime? savedAt) => switch (json) {
      {'next': final String? next, 'results': final List<Object?> results} => (
        items: results.map(MyReport.fromJson).toList(),
        // The next page needs the server.
        hasMore: next != null && savedAt == null,
        savedAt: savedAt,
      ),
      _ => throw const FormatException('The answer is not a page.'),
    };

    return page == 1
        ? _copies.read('reports ${isOpen ? 'open' : 'finished'}', ask, parse)
        : callApi(() async => parse(await ask(), null));
  }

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
  (ref) => MyReportsRepository(
    ref.watch(apiClientProvider),
    copies: ref.watch(myCopiesProvider),
  ),
);
