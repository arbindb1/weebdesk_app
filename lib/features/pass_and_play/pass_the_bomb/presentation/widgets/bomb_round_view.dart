import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_pill_tag.dart';
import '../../../../../core/ui/arcade_pressable.dart';
import '../../application/bomb_game_controller.dart';
import '../../domain/bomb_fuse.dart';
import 'bomb_prompt_card.dart';
import 'bomb_visual.dart';

/// One live round. Owns the fuse, so leaving this view defuses the bomb.
/// Give it a key per round to get a fresh fuse.
class BombRoundView extends StatefulWidget {
  const BombRoundView({
    super.key,
    required this.game,
    required this.controller,
    required this.fuse,
    required this.accent,
  });

  final BombGameState game;
  final BombGameController controller;

  /// Read once, when the round opens.
  final BombFuse Function() fuse;
  final Color accent;

  @override
  State<BombRoundView> createState() => _BombRoundViewState();
}

class _BombRoundViewState extends State<BombRoundView> {
  static const Duration _step = Duration(milliseconds: 50);

  late final BombFuse _fuse = widget.fuse();
  late final Timer _timer;
  Duration _sinceBeat = Duration.zero;
  late BombStage _stage = _fuse.stage;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_step, (_) => _tick());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _tick() {
    // A call or app switch pauses the fuse instead of blowing up unseen.
    final life = WidgetsBinding.instance.lifecycleState;
    if (life != null && life != AppLifecycleState.resumed) return;

    _fuse.burn(_step);
    if (_fuse.isSpent) {
      _timer.cancel();
      widget.controller.explode();
      return;
    }
    _sinceBeat += _step;
    if (_sinceBeat >= _fuse.stage.beat) {
      _sinceBeat = Duration.zero;
      _hapticTick(_fuse.stage);
    }
    if (_stage != _fuse.stage) setState(() => _stage = _fuse.stage);
  }

  void _hapticTick(BombStage stage) => switch (stage) {
    BombStage.calm => HapticFeedback.selectionClick(),
    BombStage.fast => HapticFeedback.lightImpact(),
    BombStage.frantic => HapticFeedback.mediumImpact(),
  };

  void _pass() {
    HapticFeedback.mediumImpact();
    widget.controller.pass();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final game = widget.game;

    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 0, t.gutter, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Passes: ${game.passes}',
                  style: text.titleLarge!.tabular,
                ),
              ),
              if (game.offline) const ArcadePillTag('Offline deck'),
            ],
          ),
          Expanded(flex: 4, child: BombPromptCard(game.prompt!.prompt)),
          Expanded(
            flex: 3,
            child: Center(child: BombVisual(stage: _stage)),
          ),
          Text(
            _stage.label,
            textAlign: TextAlign.center,
            style: text.titleMedium,
          ),
          ArcadeButton(
            key: const Key('bomb-pass'),
            label: 'PASS!',
            icon: Icons.front_hand_rounded,
            accent: widget.accent,
            onPressed: _pass,
          ),
          Center(
            child: ArcadePressable(
              key: const Key('bomb-new-prompt'),
              semanticLabel: 'New Prompt',
              onTap: widget.controller.newPrompt,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      Icon(Icons.refresh_rounded, size: 20, color: t.inkMuted),
                      Text(
                        'New Prompt',
                        style: text.titleMedium!.copyWith(color: t.inkMuted),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
