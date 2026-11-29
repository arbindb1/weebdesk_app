import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_saver.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/storage/arcade_state/date_key.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/mal_clash_controller.dart';
import 'clash_result_card.dart';

/// Replay, plus Save/Share of the 9:16 card. Pops `true` to replay.
class GameOverSheet extends ConsumerStatefulWidget {
  const GameOverSheet({super.key, required this.run});

  final ClashRunState run;

  @override
  ConsumerState<GameOverSheet> createState() => _GameOverSheetState();
}

class _GameOverSheetState extends ConsumerState<GameOverSheet> {
  bool _busy = false;

  /// Inline, because a snackbar would sit behind the sheet.
  String? _status;

  String get _fileName =>
      datedPngName('mal_clash', ref.read(clockProvider)());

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
          .renderPng(context, ClashResultCard(run: widget.run));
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
    final t = context.arcade;
    final text = context.arcadeText;
    final run = widget.run;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('GAME OVER', style: text.headlineMedium),
        const SizedBox(height: 4),
        Text(
          'Streak ${run.streak}${run.isNewBest ? ' · New best!' : ''}',
          key: const Key('mal-clash-final-streak'),
          style: text.titleMedium!.copyWith(color: t.malClash).tabular,
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 240,
          child: FittedBox(
            child: ShareCardFrame(child: ClashResultCard(run: run)),
          ),
        ),
        const SizedBox(height: 16),
        ArcadeButton(
          key: const Key('mal-clash-replay'),
          label: 'Replay',
          icon: Icons.replay,
          accent: t.malClash,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ArcadeButton(
                key: const Key('mal-clash-save'),
                label: 'Save',
                icon: Icons.download_rounded,
                accent: t.malClash,
                variant: ArcadeButtonVariant.outline,
                loading: _busy,
                onPressed: _save,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Builder(
                builder: (buttonContext) => ArcadeButton(
                  key: const Key('mal-clash-share'),
                  label: 'Share',
                  icon: Icons.ios_share,
                  accent: t.malClash,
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
          Text(_status!, textAlign: TextAlign.center, style: text.labelMedium),
        ],
      ],
    );
  }
}
