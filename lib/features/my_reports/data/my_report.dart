import 'package:latlong2/latlong.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/reports/report_status.dart';

/// A report of the user, as in the list.
class MyReport {
  const MyReport({
    required this.id,
    required this.reference,
    required this.category,
    required this.description,
    required this.landmark,
    required this.point,
    required this.peopleInDanger,
    required this.status,
    required this.confirmationCount,
    required this.isGrouped,
    required this.cover,
    required this.createdAt,
  });

  /// Throws a [FormatException] when a field is missing.
  factory MyReport.fromJson(Object? json) => switch (json) {
    {
      'id': final String id,
      'reference': final String reference,
      'category': final Object? category,
      'description': final String description,
      'address': final String landmark,
      'latitude': final num latitude,
      'longitude': final num longitude,
      'people_in_danger': final bool peopleInDanger,
      'status': final String status,
      'confirmation_count': final int confirmationCount,
      'duplicate_of': final String? duplicateOf,
      'cover': final String? cover,
      'created_at': final String createdAt,
    } =>
      MyReport(
        id: id,
        reference: reference,
        category: CategorySummary.fromJson(category),
        description: description,
        landmark: landmark,
        point: LatLng(latitude.toDouble(), longitude.toDouble()),
        peopleInDanger: peopleInDanger,
        status: ReportStatus.parse(status),
        confirmationCount: confirmationCount,
        isGrouped: duplicateOf != null,
        cover: cover,
        createdAt: DateTime.parse(createdAt),
      ),
    _ => throw const FormatException('A field of the report is missing.'),
  };

  final String id;

  /// Such as `BLG-7K2M9QXA`.
  final String reference;
  final CategorySummary category;
  final String description;

  /// Empty when the user gave none.
  final String landmark;
  final LatLng point;
  final bool peopleInDanger;

  /// What to show. The timeline can be behind it.
  final ReportStatus status;

  /// Of this report only. When [isGrouped], the people who confirm are counted
  /// on the main report, which the user cannot see.
  final int confirmationCount;

  /// Whether the server joined it to a report of the same problem. It then
  /// follows that report.
  final bool isGrouped;

  /// The address of the first photo.
  final String? cover;
  final DateTime createdAt;
}

/// A report of the user, with all that happened to it.
class MyReportDetail {
  const MyReportDetail({
    required this.report,
    required this.before,
    required this.after,
    required this.timeline,
  });

  /// Throws a [FormatException] when a field is missing.
  factory MyReportDetail.fromJson(Object? json) => switch (json) {
    {
      'photos': final List<Object?> photos,
      'timeline': final List<Object?> timeline,
    } =>
      MyReportDetail(
        report: MyReport.fromJson(json),
        before: _addresses(photos, isAfter: false),
        after: _addresses(photos, isAfter: true),
        timeline: timeline.map(ReportEvent.fromJson).toList(),
      ),
    _ => throw const FormatException('A field of the report is missing.'),
  };

  static List<String> _addresses(
    List<Object?> photos, {
    required bool isAfter,
  }) => [
    for (final photo in photos)
      if (photo case {'kind': final String kind, 'image': final String address})
        if ((kind == 'after') == isAfter) address,
  ];

  final MyReport report;

  /// The addresses of the photos of the problem.
  final List<String> before;

  /// The addresses of the photos of the work.
  final List<String> after;

  /// The oldest first.
  final List<ReportEvent> timeline;

  /// The work was not accepted, and the team has to come back. The server does
  /// not tell citizens about this step: only the status shows it.
  bool get isSentBack =>
      report.status == ReportStatus.inProgress &&
      timeline.lastOrNull?.type == ReportEventType.resolved;
}

/// The steps that the server shows to a citizen.
enum ReportEventType {
  created,
  verified,
  rejected,
  assigned,
  started,
  resolved,
  closed,
  grouped,

  /// A step that this version of the app does not know yet.
  unknown,
}

/// One step in the life of a report.
class ReportEvent {
  const ReportEvent({
    required this.type,
    required this.note,
    required this.createdAt,
  });

  /// Throws a [FormatException] when a field is missing.
  factory ReportEvent.fromJson(Object? json) => switch (json) {
    {
      'type': final String type,
      'note': final String note,
      'created_at': final String createdAt,
    } =>
      ReportEvent(
        type:
            ReportEventType.values.asNameMap()[type] ?? ReportEventType.unknown,
        note: note,
        createdAt: DateTime.parse(createdAt),
      ),
    _ => throw const FormatException('A field of the step is missing.'),
  };

  final ReportEventType type;

  /// Written by the staff, in any language. Often empty.
  final String note;
  final DateTime createdAt;
}
