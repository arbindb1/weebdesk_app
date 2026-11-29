import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_saver.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/storage/arcade_state/date_key.dart';
import '../../../../core/ui/arcade_button.dart';

/// Save + Share for a 9:16 card via the off-screen [ShareCardRenderer].
/// Both are disabled while exporting; status is shown inline.
class CardExportButtons extends ConsumerStatefulWidget {
  const CardExportButtons({
    super.key,
    required this.card,
    required this.filePrefix,
    required this.accent,
    this.precache = const [],
  });

  final Widget card;

  /// Images the card paints; decoded before capture.
  final List<ImageProvider> precache;

  /// File name stem: `<prefix>_<yyyymmdd>.png`.
  final String filePrefix;
  final Color accent;

  @override
  ConsumerState<CardExportButtons> createState() => _CardExportButtonsState();
}

class _CardExportButtonsState extends ConsumerState<CardExportButtons> {
  bool _busy = false;
  String? _status;

  String get _fileName =>
      datedPngName(widget.filePrefix, ref.read(clockProvider)());

  Future<void> _export(Future<String?> Function(Uint8List bytes) use) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = null;
    });
    String? status;
    try {
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, widget.card, precache: widget.precache);
      status = await use(bytes);
    } catch (_) {
      status = 'Could not create the image. Try again.';
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _status = status;
      });
    }
  }

  Future<void> _save() => _export((bytes) async {
    final result = await ref
        .read(imageSaverProvider)
        .saveImage(bytes, name: _fileName.replaceAll('.png', ''));
    if (result == SaveImageResult.saved) HapticFeedback.mediumImpact();
    return switch (result) {
      SaveImageResult.saved => 'Saved to your gallery.',
      SaveImageResult.accessDenied => 'Allow photo access in Settings to save.',
      SaveImageResult.noSpace => 'Not enough storage to save the image.',
      SaveImageResult.failed => 'Could not save the image. Try again.',
    };
  });

  Future<void> _share(BuildContext buttonContext) {
    // iPad anchors the share sheet to this rect.
    final box = buttonContext.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    return _export((bytes) async {
      await ref
          .read(imageSharerProvider)
          .shareImage(bytes, fileName: _fileName, origin: origin);
      return null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final prefix = widget.filePrefix;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: ArcadeButton(
                key: Key('$prefix-save'),
                label: 'Save',
                icon: Icons.download_rounded,
                accent: widget.accent,
                variant: ArcadeButtonVariant.outline,
                loading: _busy,
                onPressed: _save,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Builder(
                builder: (buttonContext) => ArcadeButton(
                  key: Key('$prefix-share'),
                  label: 'Share',
                  icon: Icons.ios_share,
                  accent: widget.accent,
                  variant: ArcadeButtonVariant.outline,
                  loading: _busy,
                  onPressed: () => _share(buttonContext),
                ),
              ),
            ),
          ],
        ),
        if (_status != null) ...[
          const SizedBox(height: 12),
          Text(
            _status!,
            textAlign: TextAlign.center,
            style: context.arcadeText.labelMedium,
          ),
        ],
      ],
    );
  }
}
