import 'dart:async';

import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/paging/paged.dart';
import 'package:salam/features/my_reports/data/my_report.dart';
import 'package:salam/features/my_reports/data/my_reports_repository.dart';

import 'fixtures.dart';

/// The reports of the user on the server. Everything answers at once, or fails
/// as told.
class FakeMyReports implements MyReportsRepository {
  /// What was asked, in order.
  final calls = <String>[];

  /// The pages of the open and of the finished reports.
  var open = <List<MyReport>>[[]];
  var finished = <List<MyReport>>[[]];
  MyReportDetail? detail;

  /// The reports of the user that were joined, by the id of the main one. The
  /// user cannot read these main reports.
  final joined = <String, String>{};
  final missing = <String>{};
  Exception? failure;

  /// Whether the server announces a next page, and then fails to give it.
  var hasBrokenEnd = false;

  /// Holds the answers back until it completes.
  Completer<void>? pause;

  /// Set when the pages are copies.
  DateTime? savedAt;

  @override
  Future<PageOf<MyReport>> readPage({
    required bool isOpen,
    required int page,
  }) async {
    calls.add('${isOpen ? 'open' : 'finished'} $page');
    final pages = isOpen ? open : finished;
    final failure = this.failure;
    await pause?.future;
    if (failure != null) throw failure;
    if (hasBrokenEnd && page > pages.length) throw const NetworkFailure();
    return (
      items: pages[page - 1],
      hasMore: hasBrokenEnd || page < pages.length,
      savedAt: savedAt,
    );
  }

  @override
  Future<MyReportDetail> read(String id) async {
    calls.add('read $id');
    final failure = this.failure;
    await pause?.future;
    if (failure != null) throw failure;
    if (joined.containsKey(id) || missing.contains(id)) {
      throw const NotFoundFailure();
    }
    return detail!;
  }

  @override
  Future<String?> findJoinedTo(String mainId) async {
    calls.add('joined to $mainId');
    return joined[mainId];
  }
}

/// A report with this [id], without a photo to download.
MyReport myReport(
  String id, {
  String status = 'submitted',
  String createdAt = '2026-12-31T17:28:00Z',
}) => MyReport.fromJson(
  reportFixture('submitted')
    ..['id'] = id
    ..['status'] = status
    ..['created_at'] = createdAt
    ..['cover'] = null,
);
