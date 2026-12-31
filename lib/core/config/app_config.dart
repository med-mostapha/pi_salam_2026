import 'package:flutter/foundation.dart';

/// Settings chosen at build time with `--dart-define-from-file=.env.dev`.
///
/// README.md lists the keys.
class AppConfig {
  const AppConfig._({required this.apiBaseUrl});

  /// Reads the settings of this build.
  ///
  /// Throws an [AppConfigException] when one is missing or wrong.
  factory AppConfig.fromEnvironment() => AppConfig.parse(
    apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
    isRelease: kReleaseMode,
  );

  /// Checks the settings. Separate from [AppConfig.fromEnvironment] for tests.
  factory AppConfig.parse({
    required String apiBaseUrl,
    required bool isRelease,
  }) {
    final value = apiBaseUrl.trim();
    if (value.isEmpty) {
      throw const AppConfigException(
        'API_BASE_URL is missing. '
        'Run the app with --dart-define-from-file=.env.dev (see README.md).',
      );
    }

    final uri = Uri.tryParse(value);
    final isWebAddress =
        uri != null &&
        (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.host.isNotEmpty;
    if (!isWebAddress) {
      throw AppConfigException(
        'API_BASE_URL must be a full address such as '
        'https://example.org, not "$value".',
      );
    }

    final hasExtraParts =
        (uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment;
    if (hasExtraParts) {
      throw AppConfigException(
        'API_BASE_URL must stop after the host or port, without a path '
        'such as /api/v1. Received "$value".',
      );
    }

    if (isRelease && !uri.isScheme('https')) {
      throw const AppConfigException(
        'A release build needs an API_BASE_URL that starts with https://.',
      );
    }

    return AppConfig._(apiBaseUrl: uri.origin);
  }

  /// Scheme, host and port of the server, without a final slash.
  final String apiBaseUrl;
}

/// A setting is missing or wrong. The message is for developers.
class AppConfigException implements Exception {
  const AppConfigException(this.message);

  final String message;

  @override
  String toString() => 'AppConfigException: $message';
}
