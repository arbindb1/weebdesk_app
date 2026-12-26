import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../presentation/widgets/pvp_forfeit_sheet.dart';
import '../../presentation/widgets/pvp_match_result_view.dart';
import '../application/tic_tac_toe_match_controller.dart';
import '../domain/tic_tac_toe_models.dart';
import 'widgets/ttt_board.dart';
import 'widgets/ttt_countdown_overlay.dart';
import 'widgets/ttt_guess_sheet.dart';
import 'widgets/ttt_hud.dart';
import 'widgets/ttt_result_extras.dart';
import 'widgets/ttt_turn_banner.dart';

/// Live Anime Tic-Tac-Toe 1v1 arena, driven by the server-synced controller.
class AnimeTicTacToePvpScreen extends ConsumerStatefulWidget {
  const AnimeTicTacToePvpScreen({super.key, required this.roomCode});

  final String roomCode;

  @override
  ConsumerState<AnimeTicTacToePvpScreen> createState() =>
      _AnimeTicTacToePvpScreenState();
}

class _AnimeTicTacToePvpScreenState
    extends ConsumerState<AnimeTicTacToePvpScreen> {
  static const Duration _winHold = Duration(milliseconds: 1100);

  late final _provider = ticTacToeMatchControllerProvider(widget.roomCode);

  TicTacToeMatchController get _ctrl => ref.read(_provider.notifier);

  /// False while the winning line is held on screen before the result.
  bool _resultReady = false;
  Timer? _holdTimer;

  @override
  void dispose() {
    _holdTimer?.cancel();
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

  void _onFinished() {
    final st = ref.read(_provider);
    if (st.winningLine == null) {
      setState(() => _resultReady = true);
      return;
    }
    if (pvpOutcome(st.settlement, st.myId) == PvpOutcome.victory) {
      HapticFeedback.heavyImpact();
    }
    _holdTimer?.cancel();
    _holdTimer = Timer(_winHold, () {
      if (mounted) setState(() => _resultReady = true);
    });
  }

  void _openCell(int index) {
    HapticFeedback.selectionClick();
    showTttGuessSheet(context, roomCode: widget.roomCode, cellIndex: index);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(_provider.select((s) => s.phase), (prev, next) {
      if (next == TicTacToePhase.finished && prev != TicTacToePhase.finished) {
        _onFinished();
      }
    });
    final s = ref.watch(_provider);

    return PopScope(
      canPop: s.isFinished || s.room == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmForfeit();
      },
      child: Scaffold(body: SafeArea(child: _body(context, s))),
    );
  }

  Widget _body(BuildContext context, TicTacToeMatchState s) {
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
    if (s.isFinished && _resultReady) {
      final iWon = pvpOutcome(s.settlement, s.myId) == PvpOutcome.victory;
      return PvpMatchResultView(
        room: room,
        myId: s.myId,
        scores: s.scores,
        settlement: s.settlement,
        accent: ArcadePalette.malClash,
        reasonLabel: tttReasonLabel(s, iWon: iWon),
        extras: [TttResultExtras(s: s)],
      );
    }

    TicTacToeMatchState read() => ref.read(_provider);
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
                    onPressed: s.isFinished ? null : _confirmForfeit,
                  ),
                  Expanded(child: TttHud(s: s)),
                ],
              ),
              if (s.isFinished)
                Text(
                  'GAME OVER',
                  style: text.titleSmall!.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                )
              else
                TttTurnBanner(read: read),
              Expanded(
                child: TttBoard(
                  s: s,
                  onCellTap: s.isMyTurn && !s.isFinished ? _openCell : null,
                ),
              ),
            ],
          ),
        ),
        if (s.phase == TicTacToePhase.countdown)
          Positioned.fill(child: TttCountdownOverlay(read: read)),
      ],
    );
  }
}
