import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../poster_snipe/presentation/widgets/frame_ticker.dart';
import '../../application/tic_tac_toe_match_controller.dart';
import '../../domain/tic_tac_toe_models.dart';

/// Opens the tap-to-claim picker for [cellIndex].
Future<void> showTttGuessSheet(
  BuildContext context, {
  required String roomCode,
  required int cellIndex,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => _CellGuessBottomSheet(roomCode: roomCode, cellIndex: cellIndex),
);

class _CellGuessBottomSheet extends ConsumerStatefulWidget {
  const _CellGuessBottomSheet({
    required this.roomCode,
    required this.cellIndex,
  });

  final String roomCode;
  final int cellIndex;

  @override
  ConsumerState<_CellGuessBottomSheet> createState() =>
      _CellGuessBottomSheetState();
}

class _CellGuessBottomSheetState extends ConsumerState<_CellGuessBottomSheet> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  late final _provider = ticTacToeMatchControllerProvider(widget.roomCode);
  late final int _openedTurn = ref.read(_provider).turnNumber;

  String? _error;
  int _shake = 0;
  bool _closed = false;

  TicTacToeMatchController get _ctrl => ref.read(_provider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _close() {
    if (_closed || !mounted) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  Future<void> _submit({int? animeId, String? title}) async {
    if (animeId == null && (title == null || title.trim().isEmpty)) return;
    final r = await _ctrl.submitMove(
      cellIndex: widget.cellIndex,
      animeId: animeId,
      title: title,
    );
    if (!mounted) return;
    if (r.isSoftError) {
      setState(() {
        _error = r.softErrorMessage;
        _shake++;
      });
      return;
    }
    if (r.turnEnded) _close();
  }

  void _onTyped(String v) {
    if (_error != null) setState(() => _error = null);
    _ctrl.searchSuggestions(v);
  }

  @override
  Widget build(BuildContext context) {
    // Never leave the player typing into a dead turn.
    ref.listen(
      _provider.select((s) => (s.activeProgressionId, s.phase, s.turnNumber)),
      (_, _) {
        final s = ref.read(_provider);
        if (!s.isMyTurn || s.turnNumber != _openedTurn) _close();
      },
    );
    final s = ref.watch(_provider);
    final t = context.arcade;
    final text = context.arcadeText;
    final row = s.hasGrid ? s.rows[widget.cellIndex ~/ 3] : null;
    final col = s.hasGrid ? s.cols[widget.cellIndex % 3] : null;
    final shown = s.suggestions.take(5).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _PromptChip(label: row?.label ?? '…'),
                        Text(
                          '×',
                          style: text.titleMedium!.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        _PromptChip(label: col?.label ?? '…'),
                      ],
                    ),
                  ),
                  _SecondsBadge(read: () => ref.read(_provider)),
                ],
              ),
              Text(
                'Wrong criteria passes your turn',
                style: text.labelMedium!.copyWith(
                  color: ArcadePalette.slashRed,
                  fontWeight: FontWeight.w800,
                ),
              ),
              _InputRow(
                controller: _text,
                focusNode: _focus,
                busy: s.isSubmitting,
                onChanged: _onTyped,
                onSubmit: () => _submit(title: _text.text),
              ),
              if (_error != null) _ErrorBanner(message: _error!, nonce: _shake),
              for (final it in shown)
                _SuggestionRow(
                  item: it,
                  onTap: s.isSubmitting
                      ? null
                      : () => _submit(animeId: it.animeId, title: it.title),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromptChip extends StatelessWidget {
  const _PromptChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      constraints: const BoxConstraints(maxWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: t.ink,
        borderRadius: t.pillRadius,
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.arcadeText.labelLarge!.copyWith(
          color: t.surface,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Live seconds left, synced to the controller's `phaseEndsAt`.
class _SecondsBadge extends StatelessWidget {
  const _SecondsBadge({required this.read});

  final TicTacToeMatchState Function() read;

  @override
  Widget build(BuildContext context) {
    return FrameTicker(
      builder: (context) {
        final ms = read().remainingMs;
        final secs = ms / 1000;
        final urgent = secs < 4;
        final t = context.arcade;
        return DecoratedBox(
          decoration: BoxDecoration(
            color: urgent
                ? ArcadePalette.slashRed
                : secs < 8
                ? ArcadePalette.dailyDrop
                : ArcadePalette.blindRank,
            borderRadius: t.pillRadius,
            border: Border.all(color: t.ink, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            child: Text(
              '${secs.toStringAsFixed(1)}s',
              style: context.arcadeText.labelLarge!
                  .copyWith(
                    color: urgent ? t.surface : t.ink,
                    fontWeight: FontWeight.w900,
                  )
                  .tabular,
            ),
          ),
        );
      },
    );
  }
}

class _InputRow extends StatelessWidget {
  const _InputRow({
    required this.controller,
    required this.focusNode,
    required this.busy,
    required this.onChanged,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool busy;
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
              enabled: !busy,
              textInputAction: TextInputAction.send,
              textCapitalization: TextCapitalization.words,
              autocorrect: false,
              onChanged: onChanged,
              onSubmitted: (_) => onSubmit(),
              style: text.bodyLarge!.copyWith(color: t.ink),
              decoration: InputDecoration(
                hintText: 'Type an anime title...',
                hintStyle: text.bodyMedium!.copyWith(color: t.inkMuted),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          busy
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

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.nonce});

  final String message;
  final int nonce;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    // Re-keyed per error so each one replays the shake.
    return TweenAnimationBuilder<double>(
      key: ValueKey(nonce),
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      builder: (_, v, child) => Transform.translate(
        offset: Offset(math.sin(v * math.pi * 8) * (1 - v) * 10, 0),
        child: child,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ArcadePalette.slashRed,
          borderRadius: t.pillRadius,
          border: Border.all(color: t.ink, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            spacing: 6,
            children: [
              Icon(Icons.error_outline_rounded, size: 16, color: t.surface),
              Expanded(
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

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({required this.item, required this.onTap});

  final TicTacToeSuggestion item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final muted = ColoredBox(color: t.inkMuted.withValues(alpha: 0.2));
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          spacing: 10,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: 30,
                height: 40,
                child: item.posterUrl == null
                    ? muted
                    : CachedNetworkImage(
                        imageUrl: item.posterUrl!,
                        fit: BoxFit.cover,
                        errorWidget: (_, _, _) => muted,
                      ),
              ),
            ),
            Expanded(
              child: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.arcadeText.bodyMedium!.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
