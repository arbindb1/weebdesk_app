import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_saver.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../application/squad_builder_controller.dart';
import 'squad_share_card.dart';
import 'squad_tap_target.dart';

/// Locked squad: card preview with Save, Share, Edit, and Next Scenario.
class SquadResultView extends ConsumerStatefulWidget {
  const SquadResultView({super.key});

  @override
  ConsumerState<SquadResultView> createState() => _SquadResultViewState();
}

class _SquadResultViewState extends ConsumerState<SquadResultView> {
  bool _busy = false;

  Future<void> _export({required bool share}) async {
    if (_busy) return;
    setState(() => _busy = true);

    final state = ref.read(squadBuilderProvider);
    final renderer = ref.read(shareCardRendererProvider);
    final saver = ref.read(imageSaverProvider);
    final sharer = ref.read(imageSharerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    String? message;

    try {
      final bytes = await renderer.renderPng(
        context,
        SquadShareCard(
          scenarioTitle: state.scenario.title,
          picks: state.picks,
        ),
        precache: [
          for (final c in state.picks)
            if (c.imageUrl != null) NetworkImage(c.imageUrl!),
        ],
      );
      final fileName = datedPngName('squad', DateTime.now());
      if (share) {
        await sharer.shareImage(bytes, fileName: fileName, origin: origin);
      } else {
        final result = await saver.saveImage(
          bytes,
          name: fileName.replaceAll('.png', ''),
        );
        message = switch (result) {
          SaveImageResult.saved => 'Saved to your gallery',
          SaveImageResult.accessDenied => 'Allow photo access to save',
          SaveImageResult.noSpace => 'Not enough storage to save',
          SaveImageResult.failed => 'Could not save the card',
        };
      }
    } catch (_) {
      message = 'Could not export the card';
    }

    if (!mounted) return;
    setState(() => _busy = false);
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final state = ref.watch(squadBuilderProvider);
    final controller = ref.read(squadBuilderProvider.notifier);

    Widget button(String label, VoidCallback? onTap, {Color? fill}) {
      return SquadTapTarget(
        label: label,
        fill: fill,
        onTap: onTap,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label.toUpperCase(),
            style: context.arcadeText.labelLarge,
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.all(t.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(border: t.outline),
                  child: ShareCardFrame(
                    child: SquadShareCard(
                      scenarioTitle: state.scenario.title,
                      picks: state.picks,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: button('Edit', controller.edit)),
              const SizedBox(width: 8),
              Expanded(
                child: button(
                  'Save',
                  _busy ? null : () => _export(share: false),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: button(
                  'Share',
                  _busy ? null : () => _export(share: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          button('Next Scenario', controller.nextScenario, fill: t.arena),
        ],
      ),
    );
  }
}
