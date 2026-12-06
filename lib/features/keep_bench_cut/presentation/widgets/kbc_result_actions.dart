import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_saver.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../application/kbc_controller.dart';
import 'kbc_button.dart';
import 'kbc_share_card.dart';
import 'kbc_verdict_badge.dart';

/// Save, Share, and Next Trio, shown once the round is revealed.
class KbcResultActions extends ConsumerStatefulWidget {
  const KbcResultActions({
    super.key,
    required this.round,
    required this.onNext,
  });

  final KbcRound round;
  final VoidCallback onNext;

  @override
  ConsumerState<KbcResultActions> createState() => _KbcResultActionsState();
}

class _KbcResultActionsState extends ConsumerState<KbcResultActions> {
  bool _busy = false;

  /// Art the card needs decoded before it is captured.
  List<ImageProvider> get _art => [
    for (final c in widget.round.trio.characters)
      if (c.imageUrl case final url?) CachedNetworkImageProvider(url),
    // Same cache key as the mascot inside the export frame.
    ResizeImage(
      const AssetImage(MascotAvatar.asset),
      width: (KbcVerdictBadge.mascotSize * ShareCardFrame.pixelRatio).round(),
    ),
  ];

  Future<void> _export({required bool share}) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    final saver = ref.read(imageSaverProvider);
    final sharer = ref.read(imageSharerProvider);
    final fileName = datedPngName('keep_bench_cut', DateTime.now());

    String? message;
    try {
      final png = await ref
          .read(shareCardRendererProvider)
          .renderPng(
            context,
            KbcShareCard(round: widget.round),
            precache: _art,
          );
      if (share) {
        await sharer.shareImage(png, fileName: fileName, origin: origin);
      } else {
        final result = await saver.saveImage(
          png,
          name: fileName.replaceAll('.png', ''),
        );
        message = switch (result) {
          SaveImageResult.saved => 'Saved to your gallery.',
          SaveImageResult.accessDenied => 'Allow photo access to save.',
          SaveImageResult.noSpace => 'Not enough space to save.',
          SaveImageResult.failed => 'Could not save the card.',
        };
      }
    } catch (_) {
      message = share
          ? 'Could not share the card.'
          : 'Could not save the card.';
    }
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    // Wait for the vote so the card does not capture pre-vote numbers.
    final canExport = !_busy && widget.round.source != KbcStatsSource.counting;

    // Next steps first, then the Save/Share pair that exports the card.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        KbcButton(
          label: 'Next Trio',
          icon: Icons.arrow_forward_rounded,
          fill: t.chronoDrop,
          onTap: widget.onNext,
        ),
        NextGameButton(current: ArcadeMode.keepBenchCut, accent: t.chronoDrop),
        Row(
          spacing: 6,
          children: [
            Expanded(
              child: KbcButton(
                label: 'Save',
                icon: Icons.download_rounded,
                fill: t.surface,
                onTap: canExport ? () => _export(share: false) : null,
              ),
            ),
            Expanded(
              child: KbcButton(
                label: 'Share',
                icon: Icons.ios_share_rounded,
                fill: t.surface,
                onTap: canExport ? () => _export(share: true) : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
