import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../domain/guess_who_models.dart';
import 'gw_portrait.dart';

/// Collapsible pill showing the player's own secret character.
class GwSecretPill extends StatefulWidget {
  const GwSecretPill({super.key, required this.character});

  final GwCharacter? character;

  @override
  State<GwSecretPill> createState() => _GwSecretPillState();
}

class _GwSecretPillState extends State<GwSecretPill> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final ch = widget.character;
    if (ch == null) return const SizedBox.shrink();
    final text = context.arcadeText;

    return ArcadePressable(
      semanticLabel:
          'Your secret: ${ch.name}. Tap to ${_open ? 'collapse' : 'expand'}',
      onTap: () => setState(() => _open = !_open),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 160),
        alignment: Alignment.topCenter,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: t.dailyDrop,
            borderRadius: BorderRadius.circular(16),
            border: t.outline,
          ),
          child: _open ? _expanded(ch, text) : _collapsed(ch, text),
        ),
      ),
    );
  }

  Widget _collapsed(GwCharacter ch, TextTheme text) => Row(
    children: [
      SizedBox.square(
        dimension: 30,
        child: GwPortrait(
          url: ch.imageUrl,
          name: ch.name,
          radius: 8,
          cacheWidth: 90,
        ),
      ),
      const SizedBox(width: 6),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'YOUR SECRET',
              style: text.labelMedium!.copyWith(fontSize: 9, height: 1.1),
            ),
            Text(
              ch.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.titleSmall!.copyWith(height: 1.1),
            ),
          ],
        ),
      ),
      const Icon(Icons.expand_more_rounded, size: 18),
    ],
  );

  Widget _expanded(GwCharacter ch, TextTheme text) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: 96,
        width: 76,
        child: GwPortrait(url: ch.imageUrl, name: ch.name, radius: 10),
      ),
      const SizedBox(height: 4),
      Text(
        ch.name,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: text.titleSmall,
      ),
    ],
  );
}

class GwTurnPill extends StatelessWidget {
  const GwTurnPill({super.key, required this.myTurn, required this.busy});

  final bool myTurn;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: myTurn ? t.blindRank : t.surface,
        borderRadius: t.pillRadius,
        border: t.outline,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy || !myTurn)
              SizedBox.square(
                dimension: 12,
                child: CircularProgressIndicator(strokeWidth: 2, color: t.ink),
              )
            else
              const Icon(Icons.bolt_rounded, size: 16),
            const SizedBox(width: 5),
            Text(
              myTurn ? 'YOUR TURN' : "RIVAL'S TURN",
              maxLines: 1,
              style: context.arcadeText.labelMedium!.copyWith(
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Latest Q&A result. Keeps a fixed height so the grid never jumps.
class GwToastBanner extends StatelessWidget {
  const GwToastBanner({super.key, required this.text, this.error = false});

  final String? text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      height: 34,
      width: double.infinity,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: error ? t.redFlag : t.surface,
        borderRadius: BorderRadius.circular(12),
        border: t.outline,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: Text(
          text ?? 'Ask a question or make your final guess.',
          key: ValueKey(text),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.arcadeText.titleSmall,
        ),
      ),
    );
  }
}
