import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_image_compress_platform_interface/flutter_image_compress_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:salam/features/reporting/data/photo_folder.dart';

class _FakeFolders extends PathProviderPlatform
    with MockPlatformInterfaceMixin {
  _FakeFolders(this.path);

  final String path;

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

/// Writes what it was asked, instead of resizing.
class _FakeResizer extends UnsupportedFlutterImageCompress {
  late int minWidth;
  late int minHeight;
  late int inSampleSize;
  late bool keepExif;
  late bool autoCorrectionAngle;
  var content = [1, 2, 3];
  Exception? failure;

  @override
  Future<XFile?> compressAndGetFile(
    String path,
    String targetPath, {
    int minWidth = 1920,
    int minHeight = 1080,
    int inSampleSize = 1,
    int quality = 95,
    int rotate = 0,
    bool autoCorrectionAngle = true,
    CompressFormat format = CompressFormat.jpeg,
    bool keepExif = false,
    int numberOfRetries = 5,
  }) async {
    if (failure != null) throw failure!;
    this.minWidth = minWidth;
    this.minHeight = minHeight;
    this.inSampleSize = inSampleSize;
    this.keepExif = keepExif;
    this.autoCorrectionAngle = autoCorrectionAngle;
    File(targetPath).writeAsBytesSync(content);
    return XFile(targetPath);
  }
}

/// The longest side that the Android code of the plugin gives, as in its
/// `BitmapCompressExt.kt`.
double _longestSide(int width, int height, _FakeResizer asked) {
  final scale = max(1, min(width / asked.minWidth, height / asked.minHeight));
  return max(width, height) / scale;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory folder;
  late _FakeResizer resizer;
  final photos = PhotoFolder();

  setUp(() {
    folder = Directory.systemTemp.createTempSync('salam_photos');
    addTearDown(() => folder.deleteSync(recursive: true));
    PathProviderPlatform.instance = _FakeFolders(folder.path);
    FlutterImageCompressPlatform.instance = resizer = _FakeResizer();
  });

  Future<String> photo(int width, int height) async {
    final recorder = PictureRecorder();
    Canvas(recorder).drawPaint(Paint());
    final image = await recorder.endRecording().toImage(width, height);
    final bytes = await image.toByteData(format: ImageByteFormat.png);
    final file = File('${folder.path}/source.png');
    file.writeAsBytesSync(bytes!.buffer.asUint8List());
    return file.path;
  }

  for (final (width, height, longest, sample) in [
    (4000, 2000, 1920, 2),
    (2000, 4000, 1920, 2),
    (3000, 3000, 1920, 1),
    (1920, 1080, 1920, 1),
    (800, 600, 800, 1),
    (5000, 10, 1920, 2),
  ]) {
    test('$width × $height becomes $longest at most', () async {
      await photos.prepare(await photo(width, height));

      // One pixel of the shortest side is worth several of the longest one.
      final tolerance = max(width, height) / min(width, height);
      expect(
        _longestSide(width, height, resizer),
        closeTo(longest, tolerance > 10 ? longest * 0.2 : tolerance),
      );
      expect(resizer.inSampleSize, sample);
    });
  }

  test('removes the metadata, and turns the photo upright', () async {
    await photos.prepare(await photo(20, 10));

    expect(resizer.keepExif, isFalse);
    expect(resizer.autoCorrectionAngle, isTrue);
  });

  test('keeps the new photo and deletes the first one', () async {
    final source = await photo(20, 10);

    final ready = await photos.prepare(source);

    expect(ready, startsWith('${folder.path}/report_photos/'));
    expect(File(ready).existsSync(), isTrue);
    expect(File(source).existsSync(), isFalse);
  });

  test('a photo that cannot be used leaves nothing behind', () async {
    final broken = File('${folder.path}/broken.jpg')..writeAsStringSync('no');
    await expectLater(
      photos.prepare(broken.path),
      throwsA(isA<PhotoFailure>()),
    );

    resizer.content = [];
    await expectLater(
      photos.prepare(await photo(20, 10)),
      throwsA(isA<PhotoFailure>()),
    );

    resizer.failure = PlatformException(code: 'unknown');
    await expectLater(
      photos.prepare(await photo(20, 10)),
      throwsA(isA<PhotoFailure>()),
    );
    expect(folder.listSync(recursive: true).whereType<File>(), isEmpty);
  });

  test('deletes one photo, or all except some', () async {
    final first = await photos.prepare(await photo(20, 10));
    final second = await photos.prepare(await photo(20, 10));

    await photos.delete([first, '${folder.path}/missing.jpg']);
    expect(File(first).existsSync(), isFalse);
    expect(File(second).existsSync(), isTrue);

    final third = await photos.prepare(await photo(20, 10));
    await photos.keepOnly({third});
    expect(File(second).existsSync(), isFalse);
    expect(await photos.existing([second, third]), [third]);

    await photos.keepOnly({});
    expect(await photos.existing([third]), isEmpty);
  });
}
