import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_saver.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/storage/arcade_state/date_key.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../domain/arena_contender.dart';
import 'champion_card.dart';

/// Save + Share for the champion card. Both disabled while exporting.
class ChampionActions extends ConsumerStatefulWidget {
  const ChampionActions({
    super.key,
    required this.champion,
    required this.card,
  });

  final ArenaContender champion;
  final Widget card;

  @override
  ConsumerState<ChampionActions> createState() => _ChampionActionsState();
}

class _ChampionActionsState extends ConsumerState<ChampionActions> {
  bool _busy = false;

  String get _fileName => datedPngName('arena', ref.read(clockProvider)());

  Future<void> _export(Future<String?> Function(Uint8List bytes) use) async {
    if (_busy) return;
    setState(() => _busy = true);
    String? message;
    try {
      final art = ChampionCard.artFor(widget.champion);
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, widget.card, precache: [?art]);
      message = await use(bytes);
    } catch (_) {
      message = 'Could not create the image. Try again.';
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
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
    final accent = context.arcade.arena;
    return Row(
      children: [
        Expanded(
          child: ArcadeButton(
            key: const Key('arena-save'),
            label: 'Save',
            icon: Icons.download_rounded,
            accent: accent,
            variant: ArcadeButtonVariant.outline,
            loading: _busy,
            onPressed: _save,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Builder(
            builder: (buttonContext) => ArcadeButton(
              key: const Key('arena-share'),
              label: 'Share',
              icon: Icons.ios_share,
              accent: accent,
              loading: _busy,
              onPressed: () => _share(buttonContext),
            ),
          ),
        ),
      ],
    );
  }
}
