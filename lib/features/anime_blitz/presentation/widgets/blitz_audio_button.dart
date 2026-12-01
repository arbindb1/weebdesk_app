import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Big round play button that pulses while the OP clip plays.
class BlitzAudioButton extends StatefulWidget {
  const BlitzAudioButton({
    super.key,
    required this.isPlaying,
    required this.onTap,
  });

  final bool isPlaying;
  final VoidCallback? onTap;

  @override
  State<BlitzAudioButton> createState() => _BlitzAudioButtonState();
}

class _BlitzAudioButtonState extends State<BlitzAudioButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final Animation<double> _scale = Tween(
    begin: 1.0,
    end: 1.08,
  ).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(BlitzAudioButton old) {
    super.didUpdateWidget(old);
    if (old.isPlaying != widget.isPlaying) _sync();
  }

  void _sync() {
    if (widget.isPlaying) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.animateTo(0, duration: const Duration(milliseconds: 150));
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          label: widget.isPlaying ? 'Opening playing' : 'Play opening clip',
          child: GestureDetector(
            onTap: widget.onTap,
            child: ScaleTransition(
              scale: _scale,
              child: Container(
                width: 148,
                height: 148,
                decoration: BoxDecoration(
                  color: t.posterSnipe,
                  shape: BoxShape.circle,
                  border: t.outline,
                  boxShadow: t.hardShadow,
                ),
                child: Icon(
                  widget.isPlaying
                      ? Icons.graphic_eq_rounded
                      : Icons.play_arrow_rounded,
                  size: 76,
                  color: t.ink,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('NAME THAT OP', style: context.arcadeText.headlineSmall),
      ],
    );
  }
}
