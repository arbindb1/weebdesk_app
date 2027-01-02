import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/audio/arcade_sfx_service.dart';
import '../../../core/storage/arcade_state/arcade_state_controller.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../mascot/domain/mascot_models.dart';
import '../../mascot/presentation/widgets/mascot_avatar.dart';
import '../../progression/application/progression_controller.dart';
import '../../progression/domain/player_progression.dart';
import '../domain/seal_game.dart';
import 'widgets/foe_view.dart';
import 'widgets/seal_cards.dart';
import 'widgets/seal_hud.dart';
import 'widgets/seal_style.dart';

enum _Phase { intro, show, cast, settle, perk, over }

/// Seal Clash: memorise a foe's chain of seals and cast it back in time. The
/// player's own mascot does the fighting.
class SealClashScreen extends ConsumerStatefulWidget {
  const SealClashScreen({super.key, this.random});

  static const String modeId = 'sealClash';

  /// Test seam for a known run.
  final Random? random;

  @override
  ConsumerState<SealClashScreen> createState() => _SealClashScreenState();
}

class _SealClashScreenState extends ConsumerState<SealClashScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  static const _lead = Duration(milliseconds: 900);
  static const _gap = Duration(milliseconds: 140);
  static const _settle = Duration(milliseconds: 1100);

  late final AnimationController _clock;

  late SealGame _game = SealGame(random: widget.random);
  _Phase _phase = _Phase.intro;
  Timer? _timer;

  /// Index in the chain being shown, or -1 between seals.
  int _shown = -1;
  SealOutcome? _outcome;
  List<Perk> _perks = const [];
  int _best = 0;
  bool _newBest = false;
  RecordMatchResult? _reward;

  @override
  void initState() {
    super.initState();
    // Not lazily: leaving from the intro would first create it in dispose.
    _clock = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _onTimeUp();
      });
    WidgetsBinding.instance.addObserver(this);
    _best = ref
        .read(arcadeStateControllerProvider)
        .bonus(SealClashScreen.modeId)
        .highScore;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _clock.dispose();
    super.dispose();
  }

  /// Leaving the app mid-chain costs nothing, but the chain is replaced.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_phase != _Phase.show && _phase != _Phase.cast) return;
    if (state == AppLifecycleState.resumed) {
      _game.redeal();
      _showChain();
    } else {
      _timer?.cancel();
      _clock.stop();
    }
  }

  void _after(Duration wait, VoidCallback run) {
    _timer?.cancel();
    _timer = Timer(wait, () {
      if (mounted) run();
    });
  }

  void _start() {
    _game = SealGame(random: widget.random);
    _newBest = false;
    _reward = null;
    _showChain();
  }

  void _showChain() {
    _clock.reset();
    setState(() {
      _phase = _Phase.show;
      _shown = -1;
      _outcome = null;
    });
    _after(_lead, () => _showSeal(0));
  }

  void _showSeal(int i) {
    if (i >= _game.chain.length) {
      _clock.duration = _game.castTime;
      setState(() {
        _phase = _Phase.cast;
        _shown = -1;
      });
      _clock.forward(from: 0);
      return;
    }
    setState(() => _shown = i);
    HapticFeedback.selectionClick();
    _after(_game.showTime, () {
      // A short blank, so a repeated seal reads as two.
      setState(() => _shown = -1);
      _after(_gap, () => _showSeal(i + 1));
    });
  }

  void _onTap(Seal seal) {
    if (_phase != _Phase.cast) return;
    final outcome = _game.tap(seal, quick: _clock.value < 0.5);
    if (outcome == SealOutcome.next) {
      HapticFeedback.selectionClick();
      setState(() {});
      return;
    }
    _resolve(outcome);
  }

  void _onTimeUp() {
    if (_phase == _Phase.cast) _resolve(_game.timeUp());
  }

  void _resolve(SealOutcome outcome) {
    _clock.stop();
    final good = outcome == SealOutcome.hit || outcome == SealOutcome.critical;
    playArcadeSfx(context, good ? ArcadeSound.win : ArcadeSound.lose);
    good ? HapticFeedback.mediumImpact() : HapticFeedback.heavyImpact();
    setState(() {
      _phase = _Phase.settle;
      _outcome = outcome;
    });
    _after(_settle, _afterSettle);
  }

  void _afterSettle() {
    if (_game.isOver) return _finish();
    if (_game.earnsPerk) {
      setState(() {
        _perks = _game.offerPerks();
        _phase = _Phase.perk;
      });
      return;
    }
    _next();
  }

  void _next() {
    _game.advance();
    _showChain();
  }

  void _pick(Perk perk) {
    _game.take(perk);
    HapticFeedback.mediumImpact();
    _next();
  }

  void _finish() {
    final score = _game.score;
    setState(() {
      _phase = _Phase.over;
      _newBest = score > _best;
      _best = max(_best, score);
    });
    unawaited(
      ref
          .read(arcadeStateControllerProvider.notifier)
          .recordBonusRun(SealClashScreen.modeId, score: score),
    );
    final run = _game;
    unawaited(
      ref
          .read(progressionControllerProvider.notifier)
          .recordMatch(
            source: 'seal_clash',
            // A run is a win once the first boss has fallen.
            won: run.wave > SealGame.bossEvery,
            score: score.clamp(0, 10000),
            roundsPlayed: run.wave.clamp(1, 100),
          )
          .then((result) {
            if (mounted && identical(run, _game)) {
              setState(() => _reward = result);
            }
          }),
    );
  }

  String get _mood => switch (_outcome) {
    SealOutcome.hit => 'expr_joy',
    SealOutcome.critical => 'expr_smug',
    SealOutcome.miss => _game.isOver ? 'expr_dizzy' : 'expr_tears',
    SealOutcome.blocked => 'expr_shocked',
    _ => 'expr_determined',
  };

  @override
  Widget build(BuildContext context) {
    final loadout = ref.watch(
      progressionControllerProvider.select((p) => p.mascotLoadout),
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ArcadeScreenHeader(
              title: 'Seal Clash',
              accent: context.arcade.groupPurple,
            ),
            Expanded(
              child: switch (_phase) {
                _Phase.intro => SealIntro(
                  loadout: loadout,
                  best: _best,
                  onStart: _start,
                ),
                _Phase.perk => PerkPicker(perks: _perks, onPick: _pick),
                _Phase.over => SealResult(
                  game: _game,
                  loadout: loadout,
                  best: _best,
                  newBest: _newBest,
                  reward: _reward,
                  onAgain: _start,
                ),
                _ => _battle(loadout.feeling(_mood)),
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _battle(MascotLoadout loadout) {
    final t = context.arcade;
    final text = context.arcadeText;
    final foe = _game.foe;
    final veiled = foe.trait == FoeTrait.veil;
    final casting = _phase == _Phase.cast;
    final hit = _outcome == SealOutcome.hit || _outcome == SealOutcome.critical;

    final line = switch (_outcome) {
      SealOutcome.critical =>
        _game.foeDown ? 'CRITICAL! Foe down!' : 'CRITICAL HIT!',
      SealOutcome.hit => _game.foeDown ? 'Foe down!' : 'Hit!',
      SealOutcome.miss =>
        'Ouch! It was ${_game.answer.map((s) => s.label).join(', ')}',
      SealOutcome.blocked => 'Your ward took the blow!',
      _ =>
        casting
            ? (foe.trait == FoeTrait.mirror ? 'Cast it BACKWARDS!' : 'Cast!')
            : foe.trait.rule,
    };

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 8),
      child: LayoutBuilder(
        builder: (context, box) {
          final pad = (box.maxHeight * 0.14).clamp(48.0, 84.0);
          return Column(
            children: [
              SealHud(game: _game),
              const SizedBox(height: 6),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, stage) {
                    final size = min(
                      stage.maxWidth * 0.46,
                      stage.maxHeight - 52,
                    ).clamp(40.0, 190.0);
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        MascotAvatar(
                          key: const Key('seal-fighter'),
                          loadout: loadout,
                          size: size,
                          parts: const {MascotPart.body},
                        ),
                        Flexible(
                          // Shrinks when the text is very large.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: FoeView(
                              foe: foe,
                              size: size * 0.8,
                              hurt: hit,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SizedBox(
                height: 44,
                child: Center(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      line,
                      key: const Key('seal-line'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: text.titleMedium,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 72,
                child: Center(
                  child: casting || _phase == _Phase.settle
                      ? _slots(box.maxWidth, veiled)
                      : SealStone(
                          key: const Key('seal-shown'),
                          seal: _shown < 0 ? null : _game.chain[_shown],
                          size: 68,
                          veiled: veiled,
                        ),
                ),
              ),
              const SizedBox(height: 6),
              AnimatedBuilder(
                animation: _clock,
                builder: (context, _) => ClipRRect(
                  borderRadius: t.pillRadius,
                  child: LinearProgressIndicator(
                    minHeight: 10,
                    value: 1 - _clock.value,
                    backgroundColor: t.divider,
                    // Green while a critical hit is still on.
                    color: _clock.value < 0.5 ? t.groupGreen : t.redFlag,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SealPads(
                height: pad,
                veiled: veiled,
                onTap: casting ? _onTap : null,
              ),
            ],
          );
        },
      ),
    );
  }

  /// What has been cast so far, and how much is left.
  Widget _slots(double width, bool veiled) {
    final n = _game.chain.length;
    final size = min(40.0, (width - (n - 1) * 4) / n);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (var i = 0; i < n; i++)
          SealStone(
            seal: i < _game.entered ? _game.answer[i] : null,
            size: size,
            veiled: veiled,
          ),
      ],
    );
  }
}
