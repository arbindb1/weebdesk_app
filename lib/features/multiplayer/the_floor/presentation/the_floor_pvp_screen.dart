import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../presentation/widgets/pvp_forfeit_sheet.dart';
import '../../presentation/widgets/pvp_match_result_view.dart';
import '../application/the_floor_match_controller.dart';
import '../domain/the_floor_models.dart';
import 'widgets/floor_clock_hud.dart';
import 'widgets/floor_countdown_overlay.dart';
import 'widgets/floor_input_dock.dart';
import 'widgets/floor_result_extras.dart';
import 'widgets/floor_stage.dart';

/// Live The Floor 1v1 arena: dual chess clocks over one shared deck.
class TheFloorPvpScreen extends ConsumerStatefulWidget {
  const TheFloorPvpScreen({super.key, required this.roomCode});

  final String roomCode;

  @override
  ConsumerState<TheFloorPvpScreen> createState() => _TheFloorPvpScreenState();
}

class _TheFloorPvpScreenState extends ConsumerState<TheFloorPvpScreen> {
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();

  late final _provider = theFloorMatchControllerProvider(widget.roomCode);

  TheFloorMatchController get _ctrl => ref.read(_provider.notifier);

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _confirmForfeit() async {
    final ranked = ref.read(_provider).room?.isRanked ?? false;
    final ok = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (_) => PvpForfeitSheet(ranked: ranked),
    );
    if (ok == true) await _ctrl.forfeit();
  }

  Future<void> _guess({int? animeId, String? title}) async {
    final ok = await _ctrl.submitGuess(animeId: animeId, title: title);
    if (!mounted) return;
    if (ok) {
      _text.clear();
    } else if (_text.text.isNotEmpty) {
      // Select it so the next keystroke replaces the wrong guess.
      _text.selection = TextSelection(
        baseOffset: 0,
        extentOffset: _text.text.length,
      );
    }
  }

  void _submitText() {
    final v = _text.text.trim();
    if (v.isNotEmpty) _guess(title: v);
  }

  void _onTyped(String v) => _ctrl.searchSuggestions(v);

  @override
  Widget build(BuildContext context) {
    ref.listen(_provider.select((s) => s.phase), (prev, next) {
      if (next == TheFloorPhase.finished && prev != TheFloorPhase.finished) {
        _focus.unfocus();
        final st = ref.read(_provider);
        if (pvpOutcome(st.settlement, st.myId) == PvpOutcome.victory) {
          HapticFeedback.heavyImpact();
        }
      }
    });
    // Focus when control flips to me; release it while the opponent plays.
    ref.listen(_provider.select((s) => s.isMyTurn), (prev, mine) {
      if (!mine) {
        _focus.unfocus();
        _text.clear();
      } else if (prev != true) {
        _focus.requestFocus();
      }
    });
    final s = ref.watch(_provider);

    return PopScope(
      canPop: s.isFinished || s.room == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmForfeit();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(child: _body(context, s)),
      ),
    );
  }

  Widget _body(BuildContext context, TheFloorMatchState s) {
    final t = context.arcade;
    final text = context.arcadeText;
    if (s.room == null) {
      if (s.loading) return const Center(child: CircularProgressIndicator());
      return Center(
        child: Padding(
          padding: EdgeInsets.all(t.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 14,
            children: [
              Text(
                s.error ?? 'Could not load this match.',
                textAlign: TextAlign.center,
                style: text.bodyLarge!.copyWith(color: t.ink),
              ),
              ArcadeButton(
                label: 'Try Again',
                accent: t.malClash,
                onPressed: _ctrl.retry,
              ),
              ArcadeButton(
                label: 'Back',
                accent: t.surface,
                variant: ArcadeButtonVariant.outline,
                onPressed: () => context.go('/arcade/multiplayer'),
              ),
            ],
          ),
        ),
      );
    }
    final room = s.room!;
    if (s.isFinished) {
      return PvpMatchResultView(
        room: room,
        myId: s.myId,
        scores: s.scores,
        settlement: s.settlement,
        accent: ArcadePalette.dailyDrop,
        reasonLabel: switch (s.settlement?.reason) {
          TheFloorReason.clockExpired => 'Time Expired!',
          TheFloorReason.deckExhausted => 'Deck Cleared',
          _ => null,
        },
        extras: [FloorResultExtras(s: s)],
      );
    }

    TheFloorMatchState read() => ref.read(_provider);
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(t.gutter, 2, t.gutter, 8),
          child: Column(
            spacing: 8,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Forfeit',
                    icon: Icon(Icons.close_rounded, color: t.ink),
                    onPressed: _confirmForfeit,
                  ),
                  Expanded(child: FloorClockHud(read: read)),
                ],
              ),
              Expanded(child: FloorStage(s: s)),
              FloorInputDock(
                s: s,
                textController: _text,
                focusNode: _focus,
                onChanged: _onTyped,
                onSubmitText: _submitText,
                onPick: (it) => _guess(animeId: it.animeId, title: it.title),
                onPass: _ctrl.passCard,
              ),
            ],
          ),
        ),
        if (s.phase == TheFloorPhase.countdown)
          Positioned.fill(child: FloorCountdownOverlay(read: read)),
      ],
    );
  }
}
