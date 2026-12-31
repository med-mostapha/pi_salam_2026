import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// The camera could not be opened.
class CameraFailure implements Exception {
  const CameraFailure();
}

/// The camera app of the phone. The gallery is never offered.
///
/// It needs no permission, as long as the Android manifest does not declare the
/// one of the camera.
class PhotoCamera {
  final _picker = ImagePicker();

  /// Gives the file of a new photo, or null when the user came back without one.
  ///
  /// Throws a [CameraFailure].
  Future<String?> take() async {
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        requestFullMetadata: false,
      );
      return photo?.path;
    } on PlatformException {
      throw const CameraFailure();
    }
  }

  /// The photo that was taken while Android closed the app to free memory.
  /// Ask once, at the start.
  Future<String?> recover() async {
    try {
      return (await _picker.retrieveLostData()).file?.path;
    } on Exception {
      // The app must still open.
      return null;
    }
  }
}

final photoCameraProvider = Provider<PhotoCamera>((ref) => PhotoCamera());
