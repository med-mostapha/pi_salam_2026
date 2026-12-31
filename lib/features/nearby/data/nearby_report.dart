import 'package:latlong2/latlong.dart';
import 'package:salam/core/reports/category.dart';
import 'package:salam/core/reports/report_status.dart';

/// What a citizen can see of an open report nearby.
class NearbyReport {
  const NearbyReport({
    required this.id,
    required this.category,
    required this.description,
    required this.point,
    required this.distance,
    required this.status,
    required this.confirmationCount,
    required this.cover,
    required this.isMine,
    required this.isConfirmedByMe,
    required this.createdAt,
  });

  /// Throws a [FormatException] when a field is missing.
  factory NearbyReport.fromJson(Object? json) => switch (json) {
    {
      'id': final String id,
      'category': final Object? category,
      'description': final String description,
      'latitude': final num latitude,
      'longitude': final num longitude,
      'distance': final int distance,
      'status': final String status,
      'confirmation_count': final int confirmationCount,
      'cover': final String? cover,
      'is_mine': final bool isMine,
      'is_confirmed_by_me': final bool isConfirmedByMe,
      'created_at': final String createdAt,
    } =>
      NearbyReport(
        id: id,
        category: CategorySummary.fromJson(category),
        description: description,
        point: LatLng(latitude.toDouble(), longitude.toDouble()),
        distance: distance,
        status: ReportStatus.parse(status),
        confirmationCount: confirmationCount,
        cover: cover,
        isMine: isMine,
        isConfirmedByMe: isConfirmedByMe,
        createdAt: DateTime.parse(createdAt),
      ),
    _ => throw const FormatException('A field of the report is missing.'),
  };

  final String id;
  final CategorySummary category;

  /// Empty until an operator has verified the report.
  final String description;
  final LatLng point;

  /// In metres, from the place that was asked.
  final int distance;
  final ReportStatus status;
  final int confirmationCount;

  /// The address of the first photo. Null until an operator has verified the
  /// report.
  final String? cover;
  final bool isMine;

  /// Also true when a report of this user was joined to this one.
  final bool isConfirmedByMe;
  final DateTime createdAt;

  NearbyReport withConfirmations(int count, {required bool isConfirmedByMe}) =>
      NearbyReport(
        id: id,
        category: category,
        description: description,
        point: point,
        distance: distance,
        status: status,
        confirmationCount: count,
        cover: cover,
        isMine: isMine,
        isConfirmedByMe: isConfirmedByMe,
        createdAt: createdAt,
      );
}
