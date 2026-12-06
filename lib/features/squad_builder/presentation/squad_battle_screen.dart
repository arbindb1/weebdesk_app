import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/fx/arcade_fx.dart';
import '../../../core/ui/arcade_button.dart';
import '../../../core/storage/arcade_state/arcade_state_repository.dart';
import '../../../core/ui/arcade_icon_tile.dart';
import '../domain/auction_models.dart';
import '../domain/battle_duel.dart';
import 'widgets/battle/battle_face_off.dart';
import 'widgets/battle/battle_result_view.dart';
import 'widgets/battle/battle_scoreboard.dart';
import 'widgets/battle/stat_compare.dart';

/// Plays the 1v1 fights, then shows the winner. Pops `true` on Rematch.
class SquadBattleScreen extends ConsumerStatefulWidget {
  const SquadBattleScreen({super.key, required this.room});

  final AuctionRoom room;

  static const Duration statStep = Duration(milliseconds: 500);
  static const Duration verdictHold = Duration(milliseconds: 1200);

  /// Speed-up applied by the Fast toggle.
  static const int fastFactor = 3;

  @override
  ConsumerState<SquadBattleScreen> createState() => _SquadBattleScreenState();
}

class _SquadBattleScreenState extends ConsumerState<SquadBattleScreen> {
  late final List<BattleDuel> _duels = BattleDuel.fromRoom(widget.room);
  Timer? _timer;
  int _fight = 0;
  int _revealed = 0;
  bool _decided = false;
  bool _fast = false;
  late bool _finished = _duels.isEmpty;

  @override
  void initState() {
    super.initState();
    if (!_finished) _schedule(SquadBattleScreen.statStep);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    _timer = Timer(
      _fast ? delay ~/ SquadBattleScreen.fastFactor : delay,
      _advance,
    );
  }

  /// One beat: reveal a stat, call the fight, or move to the next one.
  void _advance() {
    if (!mounted) return;
    if (_revealed < kBattleStats.length) {
      setState(() => _revealed++);
      _play(ArcadeSound.tap);
      _schedule(SquadBattleScreen.statStep);
    } else if (!_decided) {
      setState(() => _decided = true);
      _announce(_duels[_fight].outcome);
      _schedule(SquadBattleScreen.verdictHold);
    } else if (_fight + 1 < _duels.length) {
      setState(() {
        _fight++;
        _revealed = 0;
        _decided = false;
      });
      _schedule(SquadBattleScreen.statStep);
    } else {
      _finish();
    }
  }

  void _finish() {
    _timer?.cancel();
    setState(() => _finished = true);
    final outcome = matchOutcome(_duels);
    _announce(outcome);
    if (outcome == DuelOutcome.you) {
      unawaited(ref.read(arcadeStateRepositoryProvider).incrementAuctionWins());
    }
  }

  /// Sound and haptic for a result, from your point of view.
  void _announce(DuelOutcome outcome) {
    switch (outcome) {
      case DuelOutcome.you:
        _play(ArcadeSound.win);
        ArcadeFx.hit(context);
      case DuelOutcome.rival:
        _play(ArcadeSound.lose);
        ArcadeFx.miss(context);
      case DuelOutcome.draw:
        _play(ArcadeSound.tap);
    }
  }

  void _play(ArcadeSound sound) =>
      ref.read(arcadeSfxServiceProvider).play(sound);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _finished
            ? BattleResultView(
                duels: _duels,
                onRematch: () => Navigator.of(context).pop(true),
              )
            : _arena(context),
      ),
    );
  }

  Widget _arena(BuildContext context) {
    final t = context.arcade;
    final duel = _duels[_fight];

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          BattleScoreboard(
            results: [
              for (var i = 0; i < _fight + (_decided ? 1 : 0); i++)
                _duels[i].outcome,
            ],
            total: _duels.length,
            fight: _fight + 1,
          ),
          Expanded(
            // A new key per fight resets the card animations.
            child: BattleFaceOff(
              key: ValueKey(_fight),
              duel: duel,
              decided: _decided,
            ),
          ),
          StatCompare(duel: duel, revealed: _revealed, decided: _decided),
          Row(
            spacing: 8,
            children: [
              ArcadeIconTile(
                icon: Icons.close_rounded,
                label: 'Leave battle',
                accent: t.arena,
                onTap: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: ArcadeButton(
                  label: _fast ? 'Fast: On' : 'Fast',
                  accent: t.dailyDrop,
                  variant: _fast
                      ? ArcadeButtonVariant.filled
                      : ArcadeButtonVariant.outline,
                  onPressed: () => setState(() => _fast = !_fast),
                ),
              ),
              Expanded(
                child: ArcadeButton(
                  label: 'Skip',
                  accent: t.arena,
                  variant: ArcadeButtonVariant.outline,
                  onPressed: _finish,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
