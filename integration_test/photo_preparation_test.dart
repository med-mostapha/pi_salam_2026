import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salam/features/reporting/data/photo_folder.dart';

/// Needs a phone or an emulator, because Android does the work:
/// `flutter test integration_test --dart-define-from-file=.env.dev`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a photo becomes upright, smaller, and loses its metadata', (
    tester,
  ) async {
    final folder = PhotoFolder();
    final source = File('${(await getTemporaryDirectory()).path}/source.jpg');
    await source.writeAsBytes(_withMetadata(await _jpeg(2400, 1200)));

    final ready = File(await folder.prepare(source.path));
    addTearDown(() => folder.delete([ready.path]));
    final bytes = await ready.readAsBytes();
    final image = await _decode(bytes);

    expect((image.width, image.height), (960, 1920));
    final text = String.fromCharCodes(bytes);
    expect(text, isNot(contains('Exif')));
    expect(text, isNot(contains('TestMaker')));
    expect(source.existsSync(), isFalse);
  });

  testWidgets('a small photo is not enlarged', (tester) async {
    final folder = PhotoFolder();
    final source = File('${(await getTemporaryDirectory()).path}/small.jpg');
    await source.writeAsBytes(await _jpeg(640, 480));

    final ready = File(await folder.prepare(source.path));
    addTearDown(() => folder.delete([ready.path]));
    final image = await _decode(await ready.readAsBytes());

    expect((image.width, image.height), (640, 480));
  });

  testWidgets('a file that is not a photo is refused', (tester) async {
    final source = File('${(await getTemporaryDirectory()).path}/broken.jpg');
    await source.writeAsString('not a photo');

    await expectLater(
      PhotoFolder().prepare(source.path),
      throwsA(isA<PhotoFailure>()),
    );
    expect(source.existsSync(), isFalse);
  });
}

Future<ui.Image> _decode(Uint8List bytes) async =>
    (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image;

Future<Uint8List> _jpeg(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawPaint(ui.Paint());
  final image = await recorder.endRecording().toImage(width, height);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return FlutterImageCompress.compressWithList(
    png!.buffer.asUint8List(),
    minWidth: width,
    minHeight: height,
  );
}

/// Adds the maker of the phone, and "turn it by 90 degrees" (orientation 6).
Uint8List _withMetadata(Uint8List jpeg) {
  final maker = 'TestMaker\u0000'.codeUnits;
  final exif = [
    ...'Exif\u0000\u0000'.codeUnits,
    ...[0x49, 0x49, 0x2A, 0, 8, 0, 0, 0], // Little endian, first table at 8.
    ...[2, 0], // Two entries.
    ...[0x0F, 0x01, 2, 0, maker.length, 0, 0, 0, 38, 0, 0, 0], // Maker, at 38.
    ...[0x12, 0x01, 3, 0, 1, 0, 0, 0, 6, 0, 0, 0], // Orientation 6.
    ...[0, 0, 0, 0], // No other table.
    ...maker,
  ];
  final length = exif.length + 2;
  return Uint8List.fromList([
    ...jpeg.take(2),
    ...[0xFF, 0xE1, length >> 8, length & 0xFF],
    ...exif,
    ...jpeg.skip(2),
  ]);
}
