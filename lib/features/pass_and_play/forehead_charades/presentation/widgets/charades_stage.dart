import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../application/charades_game_controller.dart';
import '../../data/charades_tilt_source.dart';
import '../../domain/tilt_detector.dart';
import '../charades_system_ui.dart';
import 'charades_play_view.dart';
import 'charades_ready_view.dart';

/// The landscape half of a round. Owns the orientation lock, the sensor and
/// every timer, so leaving this view ends all of them.
class CharadesStage extends ConsumerStatefulWidget {
  const CharadesStage({
    super.key,
    required this.game,
    required this.controller,
    required this.accent,
  });

  final CharadesGameState game;
  final CharadesGameController controller;
  final Color accent;

  @override
  ConsumerState<CharadesStage> createState() => _CharadesStageState();
}

class _CharadesStageState extends ConsumerState<CharadesStage> {
  static const Duration _holdToStart = Duration(milliseconds: 800);
  static const Duration _flashFor = Duration(milliseconds: 750);
  static const Duration _second = Duration(seconds: 1);
  static const double _upright = 3.5;

  final TiltDetector _tilt = TiltDetector();
  StreamSubscription<double>? _sensor;
  Timer? _hold;
  Timer? _countdown;
  Timer? _clock;
  Timer? _flashTimer;

  /// 3, 2, 1 once the countdown is running.
  int? _count;
  late int _secondsLeft = widget.game.length.seconds;

  /// The result being flashed; input is ignored while set.
  CharadesAction? _flash;

  bool get _playing => widget.game.phase == CharadesPhase.playing;

  @override
  void initState() {
    super.initState();
    CharadesSystemUi.enterRound();
    _listen();
  }

  @override
  void dispose() {
    _sensor?.cancel();
    _hold?.cancel();
    _countdown?.cancel();
    _clock?.cancel();
    _flashTimer?.cancel();
    CharadesSystemUi.showPortrait();
    super.dispose();
  }

  /// No sensor (or a broken one) leaves the taps to do the work.
  void _listen() {
    try {
      _sensor = ref
          .read(charadesTiltSourceProvider)()
          .listen(
            _onReading,
            onError: (Object error) => debugPrint('Tilt unavailable: $error'),
            cancelOnError: true,
          );
    } catch (error) {
      debugPrint('Tilt unavailable: $error');
    }
  }

  void _onReading(double z) {
    if (!mounted) return;
    if (_playing) {
      if (!widget.game.tiltEnabled) return;
      final action = _tilt.read(z, busy: _flash != null);
      if (action != null) _mark(action);
    } else if (_count == null) {
      // Held upright for a moment: the phone is on a forehead.
      if (z.abs() < _upright) {
        _hold ??= Timer(_holdToStart, _startCountdown);
      } else {
        _hold?.cancel();
        _hold = null;
      }
    }
  }

  void _startCountdown() {
    if (_count != null) return;
    _hold?.cancel();
    setState(() => _count = 3);
    HapticFeedback.selectionClick();
    _countdown = Timer.periodic(_second, (timer) {
      if (_paused) return;
      if (_count! > 1) {
        HapticFeedback.selectionClick();
        setState(() => _count = _count! - 1);
      } else {
        timer.cancel();
        _begin();
      }
    });
  }

  void _begin() {
    HapticFeedback.heavyImpact();
    _tilt.lock();
    widget.controller.beginPlay();
    _clock = Timer.periodic(_second, (timer) {
      if (_paused) return;
      if (_secondsLeft > 1) {
        setState(() => _secondsLeft--);
      } else {
        timer.cancel();
        HapticFeedback.heavyImpact();
        widget.controller.finish();
      }
    });
  }

  /// A call or app switch stops the clock instead of running it unseen.
  bool get _paused {
    final life = WidgetsBinding.instance.lifecycleState;
    return life != null && life != AppLifecycleState.resumed;
  }

  void _mark(CharadesAction action) {
    if (!_playing || _flash != null) return;
    // A tap made while tilted must not be followed by a tilt of the same nod.
    _tilt.lock();
    action == CharadesAction.correct
        ? HapticFeedback.mediumImpact()
        : HapticFeedback.lightImpact();
    setState(() => _flash = action);
    widget.controller.mark(action);
    _flashTimer = Timer(_flashFor, () => setState(() => _flash = null));
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.arcade.canvas,
      child: _playing
          ? CharadesPlayView(
              game: widget.game,
              accent: widget.accent,
              secondsLeft: _secondsLeft,
              flash: _flash,
              onMark: _mark,
            )
          : SafeArea(
              child: CharadesReadyView(
                count: _count,
                offline: widget.game.offline,
                accent: widget.accent,
                onStart: _startCountdown,
              ),
            ),
    );
  }
}
