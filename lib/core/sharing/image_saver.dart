import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';

enum SaveImageResult { saved, accessDenied, noSpace, failed }

abstract interface class ImageSaver {
  Future<SaveImageResult> saveImage(Uint8List bytes, {required String name});
}

/// Saves to the device gallery via `gal`.
class GalImageSaver implements ImageSaver {
  const GalImageSaver();

  @override
  Future<SaveImageResult> saveImage(
    Uint8List bytes, {
    required String name,
  }) async {
    try {
      if (!await Gal.hasPermission() && !await Gal.requestPermission()) {
        return SaveImageResult.accessDenied;
      }
      await Gal.putImageBytes(bytes, name: name);
      return SaveImageResult.saved;
    } on GalException catch (e) {
      return switch (e.type) {
        GalExceptionType.permissionDenied => SaveImageResult.accessDenied,
        GalExceptionType.notEnoughSpace => SaveImageResult.noSpace,
        _ => SaveImageResult.failed,
      };
    }
  }
}

final imageSaverProvider = Provider<ImageSaver>((ref) => const GalImageSaver());
