import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

/// The photo could not be read or saved.
class PhotoFailure implements Exception {
  const PhotoFailure();
}

/// The photos of the draft, in the private folder of the app.
class PhotoFolder {
  /// The server reduces larger photos to this size anyway.
  static const _maxSide = 1920;
  static const _quality = 80;

  Future<Directory> get _folder async => Directory(
    '${(await getApplicationSupportDirectory()).path}/report_photos',
  );

  /// Makes [source] ready to be sent, and gives the new file.
  ///
  /// The copy is upright, not too large, and without metadata such as the
  /// position or the model of the phone. [source] is deleted.
  ///
  /// Throws a [PhotoFailure].
  Future<String> prepare(String source) async {
    try {
      final folder = await (await _folder).create(recursive: true);
      final target = '${folder.path}/${const Uuid().v4()}.jpg';
      final (:side, :sample) = await _reduction(source);
      final photo = await FlutterImageCompress.compressAndGetFile(
        source,
        target,
        minWidth: side,
        minHeight: side,
        inSampleSize: sample,
        quality: _quality,
      );
      // The plugin leaves an empty file when the phone has too little memory.
      if (photo == null || await File(target).length() == 0) {
        await delete([target]);
        throw const PhotoFailure();
      }
      return target;
    } on PhotoFailure {
      rethrow;
    } on Exception {
      throw const PhotoFailure();
    } finally {
      await delete([source]);
    }
  }

  Future<void> delete(Iterable<String> photos) async {
    for (final photo in photos) {
      try {
        await File(photo).delete();
      } on FileSystemException {
        // Already gone.
      }
    }
  }

  /// Those of [photos] that are still there.
  Future<List<String>> existing(Iterable<String> photos) async => [
    for (final photo in photos)
      if (await File(photo).exists()) photo,
  ];

  /// Deletes every photo except [photos], which belong to a draft.
  Future<void> keepOnly(Set<String> photos) async {
    try {
      final files = await (await _folder).list().toList();
      await delete([
        for (final file in files)
          if (!photos.contains(file.path)) file.path,
      ]);
    } on Exception {
      // Nothing to delete, or no access. The app must still open.
    }
  }

  /// What to ask of the plugin so that the longest side becomes [_maxSide].
  ///
  /// Its two limits apply to the shortest side, not to the longest one. The same
  /// value for both also works for a photo that is turned. `sample` lets the
  /// phone read a very large photo in a smaller size, with less memory.
  Future<({int side, int sample})> _reduction(String source) async {
    final buffer = await ImmutableBuffer.fromFilePath(source);
    final ImageDescriptor image;
    try {
      image = await ImageDescriptor.encoded(buffer);
    } finally {
      buffer.dispose();
    }
    final longest = max(image.width, image.height);
    final shortest = min(image.width, image.height);
    image.dispose();

    return (
      side: max(1, (shortest * min(1, _maxSide / longest)).round()),
      sample: max(1, longest ~/ _maxSide),
    );
  }
}

final photoFolderProvider = Provider<PhotoFolder>((ref) => PhotoFolder());
