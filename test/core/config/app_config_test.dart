import 'package:flutter_test/flutter_test.dart';
import 'package:salam/core/config/app_config.dart';

void main() {
  AppConfig parse(String apiBaseUrl, {bool isRelease = false}) =>
      AppConfig.parse(apiBaseUrl: apiBaseUrl, isRelease: isRelease);

  Matcher stopsWith(String text) => throwsA(
    isA<AppConfigException>().having(
      (e) => e.message,
      'message',
      contains(text),
    ),
  );

  group('accepted addresses', () {
    const accepted = {
      'http://10.0.2.2:8000': 'http://10.0.2.2:8000',
      'http://localhost:8000/': 'http://localhost:8000',
      '  http://localhost:8000  ': 'http://localhost:8000',
      'https://example.org': 'https://example.org',
      'HTTPS://Example.org/': 'https://example.org',
    };
    for (final MapEntry(key: value, value: expected) in accepted.entries) {
      test('"$value"', () => expect(parse(value).apiBaseUrl, expected));
    }
  });

  test('a missing address stops the app and names the setting', () {
    expect(() => parse(''), stopsWith('API_BASE_URL is missing'));
    expect(() => parse('   '), stopsWith('API_BASE_URL is missing'));
  });

  group('incomplete addresses', () {
    for (final value in [
      '10.0.2.2:8000',
      'localhost:8000',
      'example.org',
      'http://',
      'ftp://example.org',
    ]) {
      test('"$value"', () => expect(() => parse(value), stopsWith(value)));
    }
  });

  group('addresses with a path', () {
    for (final value in [
      'http://10.0.2.2:8000/api/v1',
      'http://10.0.2.2:8000/?a=1',
      'http://10.0.2.2:8000/#a',
    ]) {
      test(
        '"$value"',
        () => expect(() => parse(value), stopsWith('without a path')),
      );
    }
  });

  group('release builds', () {
    test('refuse http', () {
      expect(
        () => parse('http://example.org', isRelease: true),
        stopsWith('https://'),
      );
    });

    test('accept https', () {
      expect(
        parse('https://example.org', isRelease: true).apiBaseUrl,
        'https://example.org',
      );
    });
  });

  test('a build without settings is refused', () {
    expect(AppConfig.fromEnvironment, stopsWith('API_BASE_URL is missing'));
  }, skip: const bool.hasEnvironment('API_BASE_URL'));

  group('address of the map', () {
    AppConfig parseMap(String url) => AppConfig.parse(
      apiBaseUrl: 'http://localhost:8000',
      mapTileUrl: url,
      isRelease: false,
    );

    test('is the public server unless another one is given', () {
      expect(parseMap('').mapTileUrl, contains('tile.openstreetmap.org'));
      const other = 'https://tiles.example.org/{z}/{x}/{y}.png?key=1';
      expect(parseMap(' $other ').mapTileUrl, other);
    });

    for (final url in [
      'http://tiles.example.org/{z}/{x}/{y}.png',
      'https://tiles.example.org/{z}/{x}.png',
    ]) {
      test('refuses "$url"', () {
        expect(() => parseMap(url), stopsWith('MAP_TILE_URL'));
      });
    }
  });
}
