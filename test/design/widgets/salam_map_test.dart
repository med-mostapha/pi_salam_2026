import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:salam/core/network/api_client.dart';
import 'package:salam/design/widgets/salam_map.dart';

import '../../support/fake_reporting.dart';
import '../../support/local_server.dart';
import '../../support/pump_component.dart';

void main() {
  testWidgets('tells the map server which app is asking', (tester) async {
    await pumpComponent(
      tester,
      ProviderScope(
        overrides: [
          ...FakeReporting().overrides,
          appConfigProvider.overrideWithValue(localConfig(8000)),
        ],
        child: SalamMap(
          controller: MapController(),
          center: const LatLng(18.1, -15.9),
          zoom: SalamMap.closeZoom,
        ),
      ),
    );

    final layer = tester.widget<TileLayer>(find.byType(TileLayer));
    expect(layer.tileProvider.headers['User-Agent'], contains('mr.salam.app'));
  });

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
