import 'package:salam/core/network/api_failure.dart';
import 'package:salam/l10n/generated/app_localizations.dart';

extension FailureText on AppLocalizations {
  /// The text for a failure that means the same on every screen.
  String failure(Object error) => switch (error) {
    NetworkFailure() => errorNetwork,
    TimeoutFailure() => errorTimeout,
    ServerFailure() => errorServer,
    TooManyRequestsFailure() => errorTooManyRequests,
    _ => errorUnexpected,
  };
}
