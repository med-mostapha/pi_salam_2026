import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/core/network/api_failure.dart';
import 'package:salam/core/network/api_paths.dart';
import 'package:salam/core/reports/report_status.dart';
import 'package:salam/features/reporting/data/report_draft.dart';

/// What the server says about a report that it received.
class SentReport {
  const SentReport({
    required this.id,
    required this.reference,
    required this.status,
    required this.isGrouped,
    required this.isNew,
  });

  /// Throws a [FormatException] when a field is missing.
  factory SentReport.fromJson(Object? json, {required bool isNew}) =>
      switch (json) {
        {
          'id': final String id,
          'reference': final String reference,
          'status': final String status,
          'duplicate_of': final String? duplicateOf,
        } =>
          SentReport(
            id: id,
            reference: reference,
            status: ReportStatus.parse(status),
            isGrouped: duplicateOf != null,
            isNew: isNew,
          ),
        _ => throw const FormatException('A field of the report is missing.'),
      };

  final String id;

  /// Such as `BLG-7K2M9QXA`.
  final String reference;
  final ReportStatus status;

  /// Whether the server joined it to a report of the same problem.
  final bool isGrouped;

  /// False when an earlier attempt had already arrived. The server then keeps
  /// the first version.
  final bool isNew;
}

class ReportRepository {
  const ReportRepository(this._client);

  /// Photos are heavy, and mobile networks can be slow.
  static const _sendTimeout = Duration(seconds: 180);

  final Dio _client;

  /// Sends [draft], which needs a category and a position.
  ///
  /// It is safe to call it again after any failure. Throws an [ApiFailure].
  Future<SentReport> send(
    ReportDraft draft, {
    required CancelToken cancel,
    void Function(double part)? onProgress,
  }) => callApi(() async {
    final point = draft.position!.point;
    final response = await _client.post<Object?>(
      ApiPaths.reports,
      data: FormData.fromMap({
        'client_ref': draft.clientRef,
        'category': draft.category!.code,
        'description': draft.description.trim(),
        // Never in the form 1e-7. Six decimals are about 10 cm.
        'latitude': point.latitude.toStringAsFixed(6),
        'longitude': point.longitude.toStringAsFixed(6),
        'address': draft.landmark.trim(),
        'people_in_danger': '${draft.peopleInDanger}',
        // The same field for each photo, as the server expects.
        'photos': await _read(draft.photos),
      }, ListFormat.multi),
      options: Options(sendTimeout: _sendTimeout),
      cancelToken: cancel,
      onSendProgress: (sent, total) {
        if (total > 0) onProgress?.call(sent / total);
      },
    );
    return SentReport.fromJson(
      response.data,
      isNew: response.statusCode == 201,
    );
  });

  static Future<List<MultipartFile>> _read(List<String> photos) async {
    try {
      return [
        for (final photo in photos)
          await MultipartFile.fromFile(photo, filename: 'photo.jpg'),
      ];
    } on FileSystemException {
      // The user has to take it again, as when the server refuses one.
      throw const InvalidRequestFailure({
        'photos': ['The file is missing.'],
      });
    }
  }
}

final reportRepositoryProvider = Provider<ReportRepository>(
  (ref) => ReportRepository(ref.watch(apiClientProvider)),
);
