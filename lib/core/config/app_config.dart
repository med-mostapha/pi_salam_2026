import 'package:flutter/foundation.dart';

/// Settings chosen at build time with `--dart-define-from-file=.env.dev`.
///
/// README.md lists the keys.
class AppConfig {
  const AppConfig._({required this.apiBaseUrl, required this.mapTileUrl});

  /// The public server of OpenStreetMap. For development only: it gives no
  /// guarantee, and can refuse an app.
  static const _developmentTiles =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Reads the settings of this build.
  ///
  /// Throws an [AppConfigException] when one is missing or wrong.
  factory AppConfig.fromEnvironment() => AppConfig.parse(
    apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
    mapTileUrl: const String.fromEnvironment('MAP_TILE_URL'),
    isRelease: kReleaseMode,
  );

  /// Checks the settings. Separate from [AppConfig.fromEnvironment] for tests.
  factory AppConfig.parse({
    required String apiBaseUrl,
    required bool isRelease,
    String mapTileUrl = '',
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

    final tiles = mapTileUrl.trim();
    final isTileAddress =
        tiles.startsWith('https://') &&
        ['{z}', '{x}', '{y}'].every(tiles.contains);
    if (tiles.isNotEmpty && !isTileAddress) {
      throw AppConfigException(
        'MAP_TILE_URL must start with https:// and contain {z}, {x} and {y}, '
        'not "$mapTileUrl".',
      );
    }

    return AppConfig._(
      apiBaseUrl: uri.origin,
      mapTileUrl: tiles.isEmpty ? _developmentTiles : tiles,
    );
  }

  /// Scheme, host and port of the server, without a final slash.
  final String apiBaseUrl;

  /// Where the images of the map come from, with `{z}`, `{x}` and `{y}`.
  final String mapTileUrl;
}

/// A setting is missing or wrong. The message is for developers.
class AppConfigException implements Exception {
  const AppConfigException(this.message);

  final String message;

  @override
  String toString() => 'AppConfigException: $message';
}
