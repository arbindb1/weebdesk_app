import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

abstract interface class ImageSharer {
  /// Opens the OS share sheet. A dismissed sheet is not an error.
  Future<void> shareImage(
    Uint8List bytes, {
    required String fileName,
    Rect? origin,
  });
}

class SharePlusImageSharer implements ImageSharer {
  const SharePlusImageSharer();

  @override
  Future<void> shareImage(
    Uint8List bytes, {
    required String fileName,
    Rect? origin,
  }) async {
    final file = File('${Directory.systemTemp.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        sharePositionOrigin: origin,
      ),
    );
  }
}

/// `<prefix>_<yyyymmdd>.png`
String datedPngName(String prefix, DateTime now) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${prefix}_${now.year}${two(now.month)}${two(now.day)}.png';
}

final imageSharerProvider = Provider<ImageSharer>(
  (ref) => const SharePlusImageSharer(),
);
