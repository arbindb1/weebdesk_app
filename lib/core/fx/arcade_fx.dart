import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/arcade_theme.dart';
import 'confetti_burst.dart';
import 'score_pop.dart';

/// Game-feel effects. Haptics always fire; visuals need an [ArcadeFxScope]
/// above [context] and are skipped when animations are disabled.
abstract final class ArcadeFx {
  /// Right answer: yellow flash, optional floating [label].
  static void hit(BuildContext context, {String? label}) =>
      of(context).hit(label: label);

  /// Wrong answer: screen shake, red flash, optional [label].
  static void miss(BuildContext context, {String? label}) =>
      of(context).miss(label: label);

  /// Big moment: confetti shower, optional [label].
  static void celebrate(BuildContext context, {String? label}) =>
      of(context).celebrate(label: label);

  /// Resolve once, use later: survives [context] unmounting across an await
  /// (e.g. a play view replaced by its result view).
  static ArcadeFxHandle of(BuildContext context) {
    final off =
        !context.mounted ||
        MediaQuery.maybeDisableAnimationsOf(context) == true;
    return ArcadeFxHandle._(
      off ? null : context.findAncestorStateOfType<_ArcadeFxScopeState>(),
    );
  }
}

/// Effects bound to one [ArcadeFxScope]. Haptics fire even without a scope.
class ArcadeFxHandle {
  const ArcadeFxHandle._(this._scope);

  final _ArcadeFxScopeState? _scope;

  _ArcadeFxScopeState? get _live =>
      _scope != null && _scope.mounted ? _scope : null;

  void hit({String? label}) {
    HapticFeedback.mediumImpact();
    _live?._hit(label);
  }

  void miss({String? label}) {
    HapticFeedback.heavyImpact();
    _live?._miss(label);
  }

  void celebrate({String? label}) {
    HapticFeedback.heavyImpact();
    _live?._celebrate(label);
  }
}

/// Hosts shake, flash, confetti, and score pops over [child].
class ArcadeFxScope extends StatefulWidget {
  const ArcadeFxScope({super.key, required this.child});

  final Widget child;

  @override
  State<ArcadeFxScope> createState() => _ArcadeFxScopeState();
}

class _Pop {
  _Pop(this.id, this.label, this.color);

  final int id;
  final String label;
  final Color color;
}

class _ArcadeFxScopeState extends State<ArcadeFxScope>
    with TickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  );
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  Color _flashColor = Colors.transparent;
  int _confettiSeed = 0;
  int _nextPopId = 0;
  final List<_Pop> _pops = [];

  @override
  void dispose() {
    _shake.dispose();
    _flash.dispose();
    _confetti.dispose();
    super.dispose();
  }

  void _hit(String? label) {
    final t = context.arcade;
    _flashWith(t.dailyDrop);
    _pop(label, t.dailyDrop);
  }

  void _miss(String? label) {
    final t = context.arcade;
    _shake.forward(from: 0);
    _flashWith(t.redFlag);
    _pop(label, t.redFlag);
  }

  void _celebrate(String? label) {
    final t = context.arcade;
    setState(() => _confettiSeed++);
    _confetti.forward(from: 0);
    _pop(label, t.dailyDrop);
  }

  void _flashWith(Color color) {
    setState(() => _flashColor = color);
    _flash.forward(from: 0);
  }

  void _pop(String? label, Color color) {
    if (label == null) return;
    setState(() => _pops.add(_Pop(_nextPopId++, label, color)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;

    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _shake,
          builder: (context, child) {
            final v = _shake.value;
            final dx = v == 0 || v == 1 ? 0.0 : sin(v * pi * 8) * 12 * (1 - v);
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: widget.child,
        ),
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _flash,
            builder: (context, _) {
              final v = _flash.value;
              if (v == 0 || v == 1) return const SizedBox.shrink();
              return ColoredBox(
                color: _flashColor.withValues(alpha: 0.28 * (1 - v)),
              );
            },
          ),
        ),
        ConfettiBurst(
          progress: _confetti,
          seed: _confettiSeed,
          colors: [t.dailyDrop, t.malClash, t.arena, t.redFlag, t.tierList],
        ),
        for (final pop in _pops)
          Align(
            key: ValueKey(pop.id),
            alignment: const Alignment(0, -0.35),
            child: ScorePop(
              label: pop.label,
              color: pop.color,
              onDone: () {
                if (mounted) setState(() => _pops.remove(pop));
              },
            ),
          ),
      ],
    );
  }
}
