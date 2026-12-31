import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:salam/design/widgets/salam_logo.dart';

import '../../support/pump_component.dart';

void main() {
  const folders = {1: 'assets/brand', 2: '2.0x', 3: '3.0x', 4: '4.0x'};
  for (final MapEntry(key: density, value: folder) in folders.entries) {
    test('the mark is sharp on a screen of density $density', () async {
      final path = density == 1 ? folder : 'assets/brand/$folder';
      final bytes = File('$path/logo_mark.png').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;

      expect((image.width, image.height), (224 * density, 304 * density));
      // The corners stay transparent, so that the mark fits any background.
      final pixels = await image.toByteData();
      expect(pixels!.getUint8(3), 0);
    });
  }

  testWidgets('screen readers read the name of the app', (tester) async {
    await pumpComponent(tester, const SalamLogo(height: 96));

    expect(find.bySemanticsLabel('Salam'), findsOneWidget);
    expect(tester.getSize(find.byType(SalamLogo)).height, 96);
  });
}
