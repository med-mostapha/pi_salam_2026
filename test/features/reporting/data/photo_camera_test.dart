import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:salam/features/reporting/data/photo_camera.dart';

class _FakePicker extends ImagePickerPlatform with MockPlatformInterfaceMixin {
  ImageSource? source;
  ImagePickerOptions? options;
  XFile? photo;
  LostDataResponse lost = LostDataResponse.empty();
  Exception? failure;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    this.source = source;
    this.options = options;
    if (failure != null) throw failure!;
    return photo;
  }

  @override
  Future<LostDataResponse> getLostData() async {
    if (failure != null) throw failure!;
    return lost;
  }
}

void main() {
  late _FakePicker phone;

  setUp(() => ImagePickerPlatform.instance = phone = _FakePicker());

  test('opens the camera, never the gallery', () async {
    phone.photo = XFile('/cache/1.jpg');

    expect(await PhotoCamera().take(), '/cache/1.jpg');
    expect(phone.source, ImageSource.camera);
    // The plugin copies the position into the photos that it resizes.
    expect(phone.options!.maxWidth, isNull);
    expect(phone.options!.imageQuality, isNull);
  });

  test('coming back without a photo is not an error', () async {
    expect(await PhotoCamera().take(), isNull);
  });

  test('says when there is no camera', () async {
    phone.failure = PlatformException(code: 'no_available_camera');

    await expectLater(PhotoCamera().take(), throwsA(isA<CameraFailure>()));
  });

  test('finds the photo taken while the app was closed', () async {
    expect(await PhotoCamera().recover(), isNull);

    phone.lost = LostDataResponse(
      file: XFile('/cache/2.jpg'),
      type: RetrieveType.image,
    );
    expect(await PhotoCamera().recover(), '/cache/2.jpg');

    phone.failure = MissingPluginException();
    expect(await PhotoCamera().recover(), isNull);
  });

  test('the manifest does not declare the camera permission', () {
    // Android would then refuse to open the camera app without asking first.
    final manifest = File('android/app/src/main/AndroidManifest.xml');
    expect(
      manifest.readAsStringSync(),
      isNot(contains('android.permission.CAMERA')),
    );
  });
}
