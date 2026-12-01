import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_saver.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../application/kbc_controller.dart';
import 'kbc_button.dart';
import 'kbc_share_card.dart';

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
          .renderPng(context, KbcShareCard(round: widget.round));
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

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: KbcButton(
                label: 'Save',
                icon: Icons.download_rounded,
                fill: t.surface,
                onTap: canExport ? () => _export(share: false) : null,
              ),
            ),
            const SizedBox(width: 8),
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
        const SizedBox(height: 8),
        KbcButton(
          label: 'Next Trio',
          icon: Icons.arrow_forward_rounded,
          fill: t.chronoDrop,
          filled: true,
          onTap: widget.onNext,
        ),
      ],
    );
  }
}
