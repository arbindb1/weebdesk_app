import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../domain/survival_run.dart';

/// Power-bar surge: your loadout + roll against the boss threat.
class ClashPanel extends StatefulWidget {
  const ClashPanel({
    super.key,
    required this.clash,
    required this.isFinalFloor,
    required this.onContinue,
  });

  final ClashResult clash;
  final bool isFinalFloor;
  final VoidCallback onContinue;

  @override
  State<ClashPanel> createState() => _ClashPanelState();
}

class _ClashPanelState extends State<ClashPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _surge = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _surge.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_surge.isAnimating || _done) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _surge.value = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
    } else {
      _surge.forward();
    }
  }

  void _finish() {
    if (_done || !mounted) return;
    setState(() => _done = true);
    final won = widget.clash.won;
    playArcadeSfx(context, won ? ArcadeSound.win : ArcadeSound.lose);
    HapticFeedback.heavyImpact();
  }

  @override
  void dispose() {
    _surge.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final clash = widget.clash;
    final scale =
        (clash.total > clash.threat ? clash.total : clash.threat) * 1.1;
    final won = clash.won;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('CLASH!', style: text.headlineSmall),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _surge,
            builder: (context, _) {
              final k = Curves.easeOutCubic.transform(_surge.value);
              final shown = (clash.total * k).round();
              return Column(
                children: [
                  _PowerBar(
                    label: 'YOU',
                    value: shown,
                    fraction: clash.total * k / scale,
                    color: t.blindRank,
                  ),
                  const SizedBox(height: 10),
                  _PowerBar(
                    label: 'BOSS',
                    value: clash.threat,
                    fraction: clash.threat / scale,
                    color: t.redFlag,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            'Loadout ${clash.loadout}  +  Roll ${clash.roll}  =  ${clash.total}',
            textAlign: TextAlign.center,
            style: text.labelMedium,
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: !_done
                ? const SizedBox(height: 52, key: ValueKey('wait'))
                : Column(
                    key: const ValueKey('result'),
                    children: [
                      Text(
                        won ? 'FLOOR CLEARED!' : 'DEFEATED!',
                        style: text.headlineSmall!.copyWith(
                          color: won ? t.ink : t.slashRed,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ArcadeButton(
                        key: const Key('clash-continue'),
                        label: won
                            ? (widget.isFinalFloor
                                  ? 'Claim Victory'
                                  : 'Continue')
                            : 'See Epitaph',
                        accent: won ? t.blindRank : t.redFlag,
                        onPressed: widget.onContinue,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PowerBar extends StatelessWidget {
  const _PowerBar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.color,
  });

  final String label;
  final int value;
  final double fraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Row(
      children: [
        SizedBox(width: 40, child: Text(label, style: text.labelMedium)),
        Expanded(
          child: Container(
            height: 22,
            decoration: BoxDecoration(
              color: t.canvas,
              borderRadius: BorderRadius.circular(11),
              border: t.outline,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(9),
              child: Align(
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: fraction.clamp(0.0, 1.0),
                  child: ColoredBox(color: color),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.right,
            style: text.titleMedium,
          ),
        ),
      ],
    );
  }
}
