import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/survival_models.dart';

/// Manga card that flips from its back to its face, staggered by [index].
class DraftCardTile extends StatefulWidget {
  const DraftCardTile({
    super.key,
    required this.card,
    required this.index,
    required this.onPick,
  });

  final SurvivalCard card;
  final int index;
  final VoidCallback onPick;

  @override
  State<DraftCardTile> createState() => _DraftCardTileState();
}

class _DraftCardTileState extends State<DraftCardTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _flip.value = 1;
    } else {
      Future<void>.delayed(
        Duration(milliseconds: 120 + widget.index * 140),
        () {
          if (mounted) _flip.forward();
        },
      );
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _tap() {
    if (_flip.value < 1) return;
    HapticFeedback.mediumImpact();
    playArcadeSfx(context, ArcadeSound.tap);
    widget.onPick();
  }

  @override
  Widget build(BuildContext context) {
    return ArcadePressable(
      semanticLabel: 'Pick ${widget.card.fullLabel}',
      onTap: _tap,
      child: AnimatedBuilder(
        animation: _flip,
        builder: (context, _) {
          final angle = _flip.value * math.pi;
          final showFront = _flip.value >= 0.5;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: showFront
                ? Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationY(math.pi),
                    child: _CardFace(card: widget.card),
                  )
                : const _CardBack(),
          );
        },
      ),
    );
  }
}

BoxDecoration _frame(BuildContext context, Color fill) {
  final t = context.arcade;
  return BoxDecoration(
    color: fill,
    borderRadius: t.borderRadius,
    border: t.outline,
    boxShadow: t.hardShadow,
  );
}

class _CardBack extends StatelessWidget {
  const _CardBack();

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      height: 178,
      decoration: _frame(context, t.tierList),
      child: Center(
        child: Icon(Icons.help_outline_rounded, size: 40, color: t.ink),
      ),
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({required this.card});

  final SurvivalCard card;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final fill = switch (card.kind) {
      CardKind.ally => t.blindRank,
      CardKind.weapon => t.malClash,
      CardKind.curse => t.chronoDrop,
    };

    return Container(
      height: 178,
      padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
      decoration: _frame(context, fill),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: t.ink,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              card.kind.label,
              style: text.labelMedium!.copyWith(
                color: t.surface,
                fontSize: 10,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: 8),
          _Art(card: card),
          const SizedBox(height: 6),
          Expanded(
            child: Center(
              child: Text(
                card.name,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: text.titleSmall!.copyWith(fontSize: 11.5, height: 1.15),
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              card.statLines.first,
              style: text.titleLarge!.copyWith(
                color: card.power < 0 ? t.slashRed : t.ink,
              ),
            ),
          ),
          if (card.statLines.length > 1)
            Text(
              card.statLines.skip(1).join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: text.labelSmall!.copyWith(
                color: t.ink,
                fontSize: 10,
                height: 1.1,
              ),
            ),
        ],
      ),
    );
  }
}

class _Art extends StatelessWidget {
  const _Art({required this.card});

  final SurvivalCard card;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final icon = Icon(card.icon, size: 30, color: t.ink);
    final url = card.imageUrl;

    return Container(
      width: 46,
      height: 46,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.surface,
        shape: BoxShape.circle,
        border: t.outline,
      ),
      child: url == null
          ? icon
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => icon,
            ),
    );
  }
}
