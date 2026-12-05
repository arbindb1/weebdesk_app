import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/storage/arcade_state/date_key.dart';
import '../../application/blitz_controller.dart';
import '../../application/blitz_state.dart';
import 'blitz_pressable.dart';

/// Share (exports [card] as a 9:16 PNG) and Replay.
class BlitzGameOverActions extends ConsumerStatefulWidget {
  const BlitzGameOverActions({super.key, required this.card});

  final Widget card;

  @override
  ConsumerState<BlitzGameOverActions> createState() =>
      _BlitzGameOverActionsState();
}

class _BlitzGameOverActionsState extends ConsumerState<BlitzGameOverActions> {
  bool _sharing = false;

  Future<void> _share() async {
    setState(() => _sharing = true);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    try {
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, widget.card);
      await ref
          .read(imageSharerProvider)
          .shareImage(
            bytes,
            fileName: datedPngName('anirank_blitz', ref.read(clockProvider)()),
            origin: origin,
          );
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't share the card. Try again.")),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final label = context.arcadeText.labelLarge;
    final cleared = ref.watch(
      blitzControllerProvider.select((s) => s.end == BlitzEnd.cleared),
    );
    final again = cleared ? 'Next' : 'Try again';

    return Row(
      children: [
        Expanded(
          child: BlitzPressable(
            color: t.surface,
            onTap: _sharing ? null : _share,
            semanticLabel: 'Share card',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.ios_share_rounded, color: t.ink),
                const SizedBox(width: 8),
                Text(_sharing ? 'Exporting…' : 'Share', style: label),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: BlitzPressable(
            color: t.posterSnipe,
            onTap: ref.read(blitzControllerProvider.notifier).replay,
            semanticLabel: again,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  cleared ? Icons.arrow_forward_rounded : Icons.replay_rounded,
                  color: t.ink,
                ),
                const SizedBox(width: 8),
                Text(again, style: label),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
