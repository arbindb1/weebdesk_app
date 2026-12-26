import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../poster_snipe/presentation/widgets/pulse_badge.dart';
import '../../domain/anime_chain_models.dart';

/// Suggestion strip, inline error chip and input row on my turn; a pulsing
/// waiting bar on the opponent's.
class ChainInputDock extends StatelessWidget {
  const ChainInputDock({
    super.key,
    required this.s,
    required this.textController,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitText,
    required this.onPick,
  });

  final AnimeChainMatchState s;
  final TextEditingController textController;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitText;
  final ValueChanged<AnimeChainSuggestion> onPick;

  @override
  Widget build(BuildContext context) {
    if (!s.isMyTurn) return _Waiting(s: s);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        if (s.suggestions.isNotEmpty)
          _Suggestions(items: s.suggestions, onPick: onPick),
        if (s.inlineError != null)
          _ErrorChip(message: s.inlineError!, nonce: s.errorShakeNonce),
        _InputRow(
          s: s,
          controller: textController,
          focusNode: focusNode,
          onChanged: onChanged,
          onSubmit: onSubmitText,
        ),
      ],
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.s});

  final AnimeChainMatchState s;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final name = s.room?.opponent?.displayName ?? 'opponent';
    final waiting = s.phase == AnimeChainPhase.turnActive;
    return SizedBox(
      height: 44,
      child: Center(
        child: waiting
            ? PulseBadge(
                label: "Waiting for $name to link '${s.requiredLetter}'...",
                color: t.malClash,
              )
            : Text(
                'Get ready…',
                style: text.labelLarge!.copyWith(color: t.inkMuted),
              ),
      ),
    );
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.items, required this.onPick});

  final List<AnimeChainSuggestion> items;
  final ValueChanged<AnimeChainSuggestion> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final shown = items.take(5).toList();
    return SizedBox(
      height: 44,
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
              constraints: const BoxConstraints(maxWidth: 220),
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
              decoration: BoxDecoration(
                color: t.surface,
                borderRadius: t.pillRadius,
                border: Border.all(color: t.ink, width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: SizedBox(
                      width: 26,
                      height: 34,
                      child: it.posterUrl == null
                          ? ColoredBox(color: t.inkMuted.withValues(alpha: 0.2))
                          : CachedNetworkImage(
                              imageUrl: it.posterUrl!,
                              fit: BoxFit.cover,
                              errorWidget: (_, _, _) => ColoredBox(
                                color: t.inkMuted.withValues(alpha: 0.2),
                              ),
                            ),
                    ),
                  ),
                  Flexible(
                    child: Text(
                      it.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium!.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ErrorChip extends StatelessWidget {
  const _ErrorChip({required this.message, required this.nonce});

  final String message;
  final int nonce;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    // Re-keyed per error so each one replays the shake.
    return TweenAnimationBuilder<double>(
      key: ValueKey(nonce),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      builder: (_, v, child) {
        final dx = (1 - v) * 10 * (v * 14).floor().isEven.toSign;
        return Transform.translate(offset: Offset(dx, 0), child: child);
      },
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ArcadePalette.slashRed,
          borderRadius: t.pillRadius,
          border: Border.all(color: t.ink, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Icon(Icons.error_outline_rounded, size: 16, color: t.surface),
              Flexible(
                child: Text(
                  message,
                  style: context.arcadeText.labelLarge!.copyWith(
                    color: t.surface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on bool {
  double get toSign => this ? 1 : -1;
}

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.s,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmit,
  });

  final AnimeChainMatchState s;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.only(left: 12, right: 4),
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
              enabled: !s.isSubmitting,
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.words,
              autocorrect: false,
              onChanged: onChanged,
              onSubmitted: (_) => onSubmit(),
              style: text.bodyLarge!.copyWith(color: t.ink),
              decoration: InputDecoration(
                hintText: "Anime starting with '${s.requiredLetter}'...",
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
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, v, _) => v.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Clear',
                    icon: Icon(Icons.close_rounded, color: t.inkMuted),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  ),
          ),
          s.isSubmitting
              ? const Padding(
                  padding: EdgeInsets.all(10),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
                )
              : IconButton(
                  tooltip: 'Send',
                  icon: Icon(Icons.send_rounded, color: t.ink),
                  onPressed: onSubmit,
                ),
        ],
      ),
    );
  }
}
