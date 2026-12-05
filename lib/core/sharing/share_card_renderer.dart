import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'share_card_frame.dart';

/// Turns a card widget into PNG bytes.
abstract interface class ShareCardRenderer {
  Future<Uint8List> renderPng(
    BuildContext context,
    Widget card, {
    List<ImageProvider> precache,
  });
}

/// Mounts the card in an off-screen [OverlayEntry] (painted, unlike
/// `Offstage`), captures its [RepaintBoundary], then removes it.
class OverlayShareCardRenderer implements ShareCardRenderer {
  const OverlayShareCardRenderer();

  static const Duration _precacheTimeout = Duration(seconds: 5);

  @override
  Future<Uint8List> renderPng(
    BuildContext context,
    Widget card, {
    List<ImageProvider> precache = const [],
  }) async {
    // Unreachable art must not block or fail the export: the card draws its
    // own fallback.
    await Future.wait([
      for (final image in precache)
        precacheImage(
          image,
          context,
          onError: (_, _) {},
        ).timeout(_precacheTimeout, onTimeout: () {}),
    ]);
    if (!context.mounted) throw StateError('Context unmounted before export');

    final overlay = Overlay.of(context, rootOverlay: true);
    final boundaryKey = GlobalKey();
    final entry = OverlayEntry(
      builder: (_) => Positioned(
        left: -10000,
        top: 0,
        child: RepaintBoundary(
          key: boundaryKey,
          child: ShareCardFrame(child: card),
        ),
      ),
    );

    overlay.insert(entry);
    try {
      await WidgetsBinding.instance.endOfFrame;
      final boundary =
          boundaryKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      return await capturePng(boundary);
    } finally {
      entry.remove();
      entry.dispose();
    }
  }

  /// `toImage` -> PNG bytes; always disposes the image.
  static Future<Uint8List> capturePng(
    RenderRepaintBoundary boundary, {
    double pixelRatio = ShareCardFrame.pixelRatio,
  }) async {
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('PNG encoding failed');
      return data.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }
}

final shareCardRendererProvider = Provider<ShareCardRenderer>(
  (ref) => const OverlayShareCardRenderer(),
);
