import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:salam/design/widgets/salam_map.dart';

void main() {
  test('the picture of a refusal is not shown as a map', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    final tiles = container.read(mapTilesProvider)();
    addTearDown(tiles.dispose);

    expect(
      tiles,
      isA<NetworkTileProvider>().having(
        (tiles) => tiles.attemptDecodeOfHttpErrorResponses,
        'attemptDecodeOfHttpErrorResponses',
        isFalse,
      ),
    );
  });
}
