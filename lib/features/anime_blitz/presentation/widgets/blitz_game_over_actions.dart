import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/storage/arcade_state/date_key.dart';
import 'blitz_pressable.dart';

/// Exports [card] as a 9:16 PNG via the share sheet.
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
    return BlitzPressable(
      color: t.surface,
      onTap: _sharing ? null : _share,
      semanticLabel: 'Share card',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.ios_share_rounded, color: t.ink),
          const SizedBox(width: 8),
          Text(
            _sharing ? 'Exporting…' : 'Share',
            style: context.arcadeText.labelLarge,
          ),
        ],
      ),
    );
  }
}
