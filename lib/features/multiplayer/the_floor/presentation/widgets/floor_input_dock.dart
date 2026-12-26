import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../poster_snipe/presentation/widgets/pulse_badge.dart';
import '../../domain/the_floor_models.dart';

/// On my clock: suggestions, wrong-guess chip, input + `PASS` button. On the
/// opponent's: a slim pulsing status bar.
class FloorInputDock extends StatelessWidget {
  const FloorInputDock({
    super.key,
    required this.s,
    required this.textController,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitText,
    required this.onPick,
    required this.onPass,
  });

  final TheFloorMatchState s;
  final TextEditingController textController;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitText;
  final ValueChanged<TheFloorSuggestion> onPick;
  final VoidCallback onPass;

  @override
  Widget build(BuildContext context) {
    if (!s.isMyTurn) return _Waiting(s: s);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        if (s.suggestions.isNotEmpty)
          _Suggestions(items: s.suggestions, onPick: onPick),
        if (s.wrongGuessMessage != null)
          _WrongChip(message: s.wrongGuessMessage!, nonce: s.wrongGuessNonce),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: _InputField(
                controller: textController,
                focusNode: focusNode,
                onChanged: onChanged,
                onSubmit: onSubmitText,
              ),
            ),
            _PassButton(
              penaltyMs: s.passPenaltyMs,
              busy: s.isPassing,
              onPressed: onPass,
            ),
          ],
        ),
      ],
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.s});

  final TheFloorMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return SizedBox(
      height: 44,
      child: Center(
        child: s.isDuel
            ? PulseBadge(
                label: 'Opponent on the clock — your timer is frozen',
                color: t.malClash,
              )
            : Text(
                'Get ready…',
                style: context.arcadeText.labelLarge!.copyWith(
                  color: t.inkMuted,
                ),
              ),
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.items, required this.onPick});

  final List<TheFloorSuggestion> items;
  final ValueChanged<TheFloorSuggestion> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final shown = items.take(6).toList();
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: shown.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (context, i) {
          final it = shown[i];
          return InkWell(
            borderRadius: t.pillRadius,
            onTap: () => onPick(it),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 230),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: t.pillRadius,
                border: Border.all(color: t.ink, width: 2),
              ),
              child: Text(
                it.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelMedium!.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WrongChip extends StatelessWidget {
  const _WrongChip({required this.message, required this.nonce});

  final String message;
  final int nonce;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    // Re-keyed per wrong guess so each one replays the shake.
    return TweenAnimationBuilder<double>(
      key: ValueKey(nonce),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      builder: (_, v, child) {
        final dx = (1 - v) * 10 * ((v * 14).floor().isEven ? 1 : -1);
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ArcadePalette.slashRed,
          borderRadius: t.pillRadius,
          border: Border.all(color: t.ink, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(
            message,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.arcadeText.labelLarge!.copyWith(
              color: t.surface,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 2),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.pillRadius,
        border: Border.all(color: t.ink, width: 2),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.words,
              autocorrect: false,
              onChanged: onChanged,
              // Keep the keyboard up so the next guess can start right away.
              onEditingComplete: onSubmit,
              style: text.bodyLarge!.copyWith(color: t.ink),
              decoration: InputDecoration(
                hintText: 'Name this anime...',
                hintStyle: text.bodyMedium!.copyWith(color: t.inkMuted),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          IconButton(
            visualDensity: VisualDensity.compact,
            tooltip: 'Send',
            icon: Icon(Icons.send_rounded, color: t.ink),
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}

class _PassButton extends StatelessWidget {
  const _PassButton({
    required this.penaltyMs,
    required this.busy,
    required this.onPressed,
  });

  final int penaltyMs;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final secs = (penaltyMs / 1000).toStringAsFixed(
      penaltyMs % 1000 == 0 ? 0 : 1,
    );
    return Material(
      color: ArcadePalette.slashRed.withValues(alpha: busy ? 0.5 : 1),
      shape: StadiumBorder(side: BorderSide(color: t.ink, width: 2)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: busy ? null : onPressed,
        child: SizedBox(
          width: 92,
          height: 48,
          child: Center(
            child: busy
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: t.surface,
                    ),
                  )
                : Text(
                    'PASS -${secs}s',
                    style: context.arcadeText.labelLarge!.copyWith(
                      color: t.surface,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
