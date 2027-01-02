import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/next_game_button.dart';
import '../../progression/application/progression_controller.dart';
import '../data/gatekeeper_pool.dart';
import '../domain/gatekeeper_game.dart';
import 'widgets/gatekeeper_end_view.dart';
import 'widgets/gatekeeper_hud.dart';
import 'widgets/id_card.dart';
import 'widgets/shift_report_card.dart';
import 'widgets/stamp_button.dart';

/// 60-second ID inspection: APPROVE real IDs, DENY forged ones.
class GatekeeperScreen extends ConsumerStatefulWidget {
  const GatekeeperScreen({super.key});

  static const String modeId = 'guildGatekeeper';

  @override
  ConsumerState<GatekeeperScreen> createState() => _GatekeeperScreenState();
}

class _GatekeeperScreenState extends ConsumerState<GatekeeperScreen>
    with SingleTickerProviderStateMixin {
  static const _correctHold = Duration(milliseconds: 330);
  static const _wrongHold = Duration(milliseconds: 960);

  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: GatekeeperHud.totalSeconds),
  )..addStatusListener(_onClock);
  late final Animation<double> _timeLeft = ReverseAnimation(_clock);

  late GatekeeperGame _game;
  Timer? _hold;
  int _round = 0;
  CardStamp? _stamp;
  IdField? _highlight;
  String? _callout;
  bool _locked = false;
  bool _panic = false;
  ShiftStats? _result;
  bool _newBest = false;

  @override
  void initState() {
    super.initState();
    _game = GatekeeperGame();
    _clock.forward();
  }

  @override
  void dispose() {
    _hold?.cancel();
    _clock.dispose();
    super.dispose();
  }

  void _onClock(AnimationStatus status) {
    if (status == AnimationStatus.completed) _finish(survived: true);
  }

  void _decide({required bool approve}) {
    if (_locked || _result != null) return;
    final visitor = _game.visitor;
    final right = _game.judge(approve: approve);
    playArcadeSfx(context, right ? ArcadeSound.win : ArcadeSound.lose);
    if (right) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.heavyImpact();
    }
    setState(() {
      _locked = true;
      _stamp = approve ? CardStamp.approved : CardStamp.denied;
      if (!right) {
        _highlight = visitor.forgery?.field;
        _callout = visitor.callout;
        _panic = true;
      }
    });
    _hold?.cancel();
    _hold = Timer(right ? _correctHold : _wrongHold, _advance);
  }

  void _advance() {
    if (!mounted || _result != null) return;
    if (_game.isOver) {
      _finish(survived: false);
      return;
    }
    setState(() {
      _game.nextVisitor();
      _round++;
      _stamp = null;
      _highlight = null;
      _callout = null;
      _panic = false;
      _locked = false;
    });
  }

  void _finish({required bool survived}) {
    if (_result != null) return;
    _hold?.cancel();
    _clock.stop();
    final prev = ref
        .read(arcadeStateControllerProvider)
        .bonus(GatekeeperScreen.modeId)
        .highScore;
    final score = _game.score;
    // A shift nobody judged a visitor in is not a play.
    if (_game.decisions > 0) {
      unawaited(
        ref
            .read(arcadeStateControllerProvider.notifier)
            .recordBonusRun(GatekeeperScreen.modeId, score: score),
      );
      unawaited(
        ref
            .read(progressionControllerProvider.notifier)
            .recordMatch(
              source: 'guild_gatekeeper',
              won: survived,
              score: score.clamp(0, 10000),
            ),
      );
    }
    setState(() {
      _newBest = score > prev;
      _panic = false;
      _result = ShiftStats(
        cleared: _game.correct,
        accuracy: _game.accuracyPercent,
        score: score,
        best: max(prev, score),
        survived: survived,
      );
    });
  }

  void _playAgain() {
    setState(() {
      _game = GatekeeperGame();
      _round = 0;
      _stamp = null;
      _highlight = null;
      _callout = null;
      _locked = false;
      _panic = false;
      _result = null;
      _newBest = false;
    });
    _clock
      ..reset()
      ..forward();
  }

  void _nextGame() {
    final routes = NextGameButton.routes.values.toList();
    GoRouter.of(context).pushReplacement(routes[Random().nextInt(routes.length)]);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final result = _result;
    return Scaffold(
      body: SafeArea(
        child: result != null
            ? GatekeeperEndView(
                stats: result,
                newBest: _newBest,
                onPlayAgain: _playAgain,
                onNextGame: _nextGame,
              )
            : Padding(
                padding: EdgeInsets.fromLTRB(t.gutter, 8, t.gutter, 8),
                child: Column(
                  children: [
                    GatekeeperHud(
                      timeLeft: _timeLeft,
                      lives: _game.lives,
                      score: _game.score,
                      multiplier: _game.multiplier,
                      panic: _panic,
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: t.offset,
                          bottom: t.offset,
                        ),
                        child: _CardStage(
                          round: _round,
                          visitor: _game.visitor,
                          stamp: _stamp,
                          highlight: _highlight,
                          callout: _callout,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: EdgeInsets.only(right: t.offset),
                      child: Row(
                        spacing: 12,
                        children: [
                          Expanded(
                            child: StampButton(
                              label: 'APPROVE',
                              icon: Icons.check_rounded,
                              color: t.blindRank,
                              onTap: _locked
                                  ? null
                                  : () => _decide(approve: true),
                            ),
                          ),
                          Expanded(
                            child: StampButton(
                              label: 'DENY',
                              icon: Icons.close_rounded,
                              color: t.redFlag,
                              onTap: _locked
                                  ? null
                                  : () => _decide(approve: false),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}

/// Slides each new visitor card in over 220ms.
class _CardStage extends StatelessWidget {
  const _CardStage({
    required this.round,
    required this.visitor,
    required this.stamp,
    required this.highlight,
    required this.callout,
  });

  final int round;
  final Visitor visitor;
  final CardStamp? stamp;
  final IdField? highlight;
  final String? callout;

  @override
  Widget build(BuildContext context) {
    final instant = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: Duration(milliseconds: instant ? 0 : 220),
      switchInCurve: Curves.easeOutCubic,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.35, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
      layoutBuilder: (current, previous) => Stack(
        fit: StackFit.expand,
        children: [...previous, ?current],
      ),
      child: GatekeeperIdCard(
        key: ValueKey(round),
        visitor: visitor,
        stamp: stamp,
        highlight: highlight,
        callout: callout,
      ),
    );
  }
}
