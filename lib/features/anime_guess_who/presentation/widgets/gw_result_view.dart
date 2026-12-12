import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/image_sharer.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/sharing/share_card_renderer.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/mascot_avatar.dart';
import '../../../../core/ui/next_game_button.dart';
import '../../../arcade/domain/arcade_mode.dart';
import '../../application/guess_who_controller.dart';
import '../../domain/guess_who_models.dart';
import 'gw_portrait.dart';
import 'gw_share_card.dart';

class GwResultView extends ConsumerStatefulWidget {
  const GwResultView({super.key});

  @override
  ConsumerState<GwResultView> createState() => _GwResultViewState();
}

class _GwResultViewState extends ConsumerState<GwResultView> {
  bool _sharing = false;

  Future<void> _share(GwShareCard card) async {
    setState(() => _sharing = true);
    final messenger = ScaffoldMessenger.maybeOf(context);
    try {
      final bytes = await ref
          .read(shareCardRendererProvider)
          .renderPng(
            context,
            card,
            precache: [
              for (final c in [card.me, card.rival])
                if (c != null && c.imageUrl.isNotEmpty)
                  CachedNetworkImageProvider(c.imageUrl),
            ],
          );
      await ref
          .read(imageSharerProvider)
          .shareImage(
            bytes,
            fileName: datedPngName('guess_who', DateTime.now()),
          );
    } catch (_) {
      messenger?.showSnackBar(
        const SnackBar(content: Text('Could not share the card. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final s = ref.watch(guessWhoControllerProvider);
    final c = ref.read(guessWhoControllerProvider.notifier);
    final won = s.iWon ?? false;
    final me = s.byId(s.mySecretId);
    final rival = s.byId(s.rivalSecretId);
    final card = GwShareCard(won: won, turns: s.turns, me: me, rival: rival);

    return ListView(
      padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, 24),
      children: [
        Row(
          children: [
            MascotAvatar(
              mood: won ? MascotMood.celebrate : MascotMood.panic,
              size: 64,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      won ? 'YOU WIN!' : 'RIVAL WINS',
                      style: text.headlineMedium,
                    ),
                  ),
                  Text(
                    '${s.turns} ${s.turns == 1 ? 'turn' : 'turns'} taken',
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 190,
          child: Row(
            children: [
              Expanded(
                child: _FlipReveal(label: 'YOU', ch: me, color: t.dailyDrop),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _FlipReveal(
                  label: 'RIVAL',
                  ch: rival,
                  color: t.redFlag,
                  delayed: true,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ArcadeButton(
          label: 'Rematch',
          icon: Icons.replay_rounded,
          accent: t.blindRank,
          onPressed: c.rematch,
        ),
        const SizedBox(height: 10),
        const NextGameButton(
          current: ArcadeMode.arena1v1,
          accent: Color(0xFFFFD25C),
        ),
        const SizedBox(height: 18),
        Center(
          child: Container(
            width: 216,
            height: 384,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: t.outline,
              boxShadow: t.hardShadow,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: FittedBox(
                fit: BoxFit.fill,
                child: ShareCardFrame(child: card),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ArcadeButton(
          label: 'Share Card',
          icon: Icons.ios_share_rounded,
          accent: t.malClash,
          loading: _sharing,
          onPressed: _sharing ? null : () => _share(card),
        ),
      ],
    );
  }
}

/// Portrait that flips from a "?" back to the revealed face.
class _FlipReveal extends StatelessWidget {
  const _FlipReveal({
    required this.label,
    required this.ch,
    required this.color,
    this.delayed = false,
  });

  final String label;
  final GwCharacter? ch;
  final Color color;
  final bool delayed;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(
            color: color,
            borderRadius: t.pillRadius,
            border: t.outline,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: text.labelMedium,
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: reduce ? 1 : 0, end: 1),
            duration: Duration(milliseconds: delayed ? 1300 : 900),
            curve: delayed
                ? const Interval(0.45, 1, curve: Curves.easeInOut)
                : Curves.easeInOut,
            builder: (context, v, _) {
              final front = v >= 0.5;
              final angle = v * math.pi;
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.002)
                  ..rotateY(front ? angle - math.pi : angle),
                child: front
                    ? GwPortrait(
                        url: ch?.imageUrl ?? '',
                        name: ch?.name ?? '?',
                        radius: 14,
                        cacheWidth: 400,
                      )
                    : Container(
                        decoration: BoxDecoration(
                          color: t.ink,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '?',
                          style: text.displayMedium!.copyWith(color: t.surface),
                        ),
                      ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Text(
          ch?.name ?? '?',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: text.titleSmall,
        ),
      ],
    );
  }
}
