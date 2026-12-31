import 'package:latlong2/latlong.dart';
import 'package:salam/core/reports/category.dart';
import 'package:uuid/uuid.dart';

/// Where the problem is.
class ReportPosition {
  const ReportPosition(this.point, {this.accuracy = 0});

  factory ReportPosition.fromJson(Object? json) => switch (json) {
    {
      'latitude': final num latitude,
      'longitude': final num longitude,
      'accuracy': final num accuracy,
    } =>
      ReportPosition(
        LatLng(latitude.toDouble(), longitude.toDouble()),
        accuracy: accuracy.toDouble(),
      ),
    _ => throw const FormatException('A field of the position is missing.'),
  };

  final LatLng point;

  /// How far the phone can be from [point], in metres. Zero when the user
  /// placed the pin.
  final double accuracy;

  Map<String, Object?> toJson() => {
    'latitude': point.latitude,
    'longitude': point.longitude,
    'accuracy': accuracy,
  };
}

/// A report that is not sent yet.
class ReportDraft {
  const ReportDraft._({
    required this.clientRef,
    this.photos = const [],
    this.category,
    this.position,
    this.landmark = '',
    this.description = '',
    this.peopleInDanger = false,
  });

  factory ReportDraft.empty() => ReportDraft._(clientRef: const Uuid().v4());

  /// Throws a [FormatException] when a field is missing.
  factory ReportDraft.fromJson(Object? json) => switch (json) {
    {
      'client_ref': final String clientRef,
      'photos': final List<Object?> photos,
      'category': final Object? category,
      'position': final Object? position,
      'landmark': final String landmark,
      'description': final String description,
      'people_in_danger': final bool peopleInDanger,
    }
        when photos.every((photo) => photo is String) =>
      ReportDraft._(
        clientRef: clientRef,
        photos: List.unmodifiable(photos.cast<String>()),
        category: category == null ? null : Category.fromJson(category),
        position: position == null ? null : ReportPosition.fromJson(position),
        landmark: landmark,
        description: description,
        peopleInDanger: peopleInDanger,
      ),
    _ => throw const FormatException('A field of the draft is missing.'),
  };

  /// The limits of the server.
  static const maxPhotos = 5;
  static const maxDescription = 2000;
  static const maxLandmark = 255;

  /// Chosen once and never changed: the server keeps a single report for it,
  /// even when the app sends it twice.
  final String clientRef;

  /// The files of the photos, ready to be sent.
  final List<String> photos;
  final Category? category;
  final ReportPosition? position;

  /// Free text that helps to find the place. The server calls it `address`.
  final String landmark;
  final String description;
  final bool peopleInDanger;

  /// Whether nothing would be lost without it.
  bool get isEmpty => photos.isEmpty && description.isEmpty && landmark.isEmpty;

  ReportDraft copyWith({
    List<String>? photos,
    Category? category,
    ReportPosition? position,
    String? landmark,
    String? description,
    bool? peopleInDanger,
  }) => ReportDraft._(
    clientRef: clientRef,
    photos: photos == null ? this.photos : List.unmodifiable(photos),
    category: category ?? this.category,
    position: position ?? this.position,
    landmark: landmark ?? this.landmark,
    description: description ?? this.description,
    peopleInDanger: peopleInDanger ?? this.peopleInDanger,
  );

  Map<String, Object?> toJson() => {
    'client_ref': clientRef,
    'photos': photos,
    'category': category?.toJson(),
    'position': position?.toJson(),
    'landmark': landmark,
    'description': description,
    'people_in_danger': peopleInDanger,
  };
}
