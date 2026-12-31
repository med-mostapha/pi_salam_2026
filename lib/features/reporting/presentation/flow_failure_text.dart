import 'package:salam/core/network/api_failure.dart';
import 'package:salam/features/reporting/data/photo_camera.dart';
import 'package:salam/features/reporting/data/photo_folder.dart';
import 'package:salam/l10n/failure_text.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

extension FlowFailureText on AppLocalizations {
  /// The text for anything that can fail while making a report.
  String flowFailure(Exception error) => switch (error) {
    CameraFailure() => errorCamera,
    PhotoFailure() => errorPhoto,
    ConflictFailure() || NotFoundFailure() => errorReportChanged,
    InvalidRequestFailure() when error.concerns('photos') => errorPhotoRefused,
    InvalidRequestFailure() when error.concerns('category') =>
      errorCategoryRefused,
    InvalidRequestFailure()
        when error.concerns('latitude') || error.concerns('longitude') =>
      errorPlaceRefused,
    InvalidRequestFailure()
        when error.concerns('description') || error.concerns('address') =>
      errorTextRefused,
    _ => failure(error),
  };
}
