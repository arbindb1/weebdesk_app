import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/storage/arcade_state/date_key.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../domain/imposter_models.dart';
import 'imposter_share_card.dart';
import 'imposter_widgets.dart';

/// Result screen body shared by Online Room and Pass the Phone.
class ImposterResultView extends ConsumerStatefulWidget {
  const ImposterResultView({
    super.key,
    required this.imposterName,
    required this.character,
    required this.won,
    required this.clues,
    required this.nextLabel,
    this.onNext,
    this.waitingLabel,
  });

  final String imposterName;
  final ImposterCharacter character;

  /// Whether the viewer's side won.
  final bool won;
  final List<ImposterClueEntry> clues;
  final String nextLabel;

  /// Null shows [waitingLabel] instead of the button.
  final VoidCallback? onNext;
  final String? waitingLabel;

  @override
  ConsumerState<ImposterResultView> createState() => _ImposterResultViewState();
}

class _ImposterResultViewState extends ConsumerState<ImposterResultView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      playArcadeSfx(context, widget.won ? ArcadeSound.win : ArcadeSound.lose);
      HapticFeedback.mediumImpact();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _flip.value = 1;
    } else if (!_flip.isAnimating && _flip.value == 0) {
      _flip.forward();
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  ImposterShareCard get _card => ImposterShareCard(
    character: widget.character,
    imposterName: widget.imposterName,
    clues: widget.clues,
  );

  Future<void> _share() async {
    setState(() => _sharing = true);
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    try {
      final art = ImposterPortrait.artFor(widget.character);
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(context, _card, precache: [?art]);
      await ref
          .read(imageSharerProvider)
          .shareImage(
            bytes,
            fileName: datedPngName('anirank_imposter', ref.read(clockProvider)()),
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
    final text = context.arcadeText;
    final accent = imposterAccent(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 32),
      children: [
        Row(
          children: [
            MascotAvatar(
              mood: widget.won ? MascotMood.celebrate : MascotMood.panic,
              size: 56,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.won ? 'Your side wins!' : 'Your side lost…',
                style: text.headlineSmall,
                maxLines: 2,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AnimatedBuilder(
          animation: _flip,
          builder: (context, _) {
            final angle = _flip.value * math.pi;
            final back = angle > math.pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY(back ? angle - math.pi : angle),
              child: back ? _revealCard(context) : _coverCard(context),
            );
          },
        ),
        const SizedBox(height: 20),
        if (widget.clues.isNotEmpty) ...[
          Text('CLUE RECAP', style: text.labelSmall),
          const SizedBox(height: 8),
        ],
        for (final c in widget.clues)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    c.player,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium!.copyWith(
                      color: c.isImposter ? t.slashRed : t.ink,
                    ),
                  ),
                ),
                WordBubble(word: c.word, sus: c.isImposter),
              ],
            ),
          ),
        const SizedBox(height: 16),
        if (widget.onNext != null)
          ArcadeButton(
            label: widget.nextLabel,
            accent: accent,
            icon: Icons.skip_next_rounded,
            onPressed: widget.onNext,
          )
        else
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: t.pillRadius,
                border: t.outline,
              ),
              child: Text(
                widget.waitingLabel ?? 'Waiting for host...',
                style: text.labelLarge,
              ),
            ),
          ),
        const SizedBox(height: 12),
        ArcadeButton(
          label: _sharing ? 'Exporting…' : 'Share card',
          accent: t.surface,
          variant: ArcadeButtonVariant.outline,
          icon: Icons.ios_share_rounded,
          onPressed: _sharing ? null : _share,
        ),
        const SizedBox(height: 12),
        // Live preview of the exported 9:16 card.
        Center(
          child: SizedBox(
            width: 180,
            height: 320,
            child: DecoratedBox(
              decoration: BoxDecoration(border: t.outline),
              child: FittedBox(child: ShareCardFrame(child: _card)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _coverCard(BuildContext context) {
    return ArcadeTile(
      filled: true,
      accent: imposterAccent(context),
      child: SizedBox(
        height: 120,
        child: Center(
          child: Text('WHO WAS IT?', style: context.arcadeText.headlineMedium),
        ),
      ),
    );
  }

  Widget _revealCard(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return ArcadeTile(
      child: Column(
        children: [
          Text('THE IMPOSTER WAS', style: text.labelSmall),
          const SizedBox(height: 4),
          Text(
            widget.imposterName,
            style: text.headlineSmall!.copyWith(color: t.slashRed),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 150,
            width: 112,
            child: ImposterPortrait(character: widget.character),
          ),
          const SizedBox(height: 8),
          Text(
            widget.character.name,
            style: text.titleLarge,
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
          if (widget.character.series != null)
            Text(widget.character.series!, style: text.bodySmall),
        ],
      ),
    );
  }
}
