import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../application/daily_drop_audio_controller.dart';
import '../../domain/daily_drop_puzzle.dart';

/// 1s / 2s / 4s clip buttons. Locked until unlocked by a wrong guess.
class ClipStrip extends StatelessWidget {
  const ClipStrip({
    super.key,
    required this.clips,
    required this.audio,
    required this.unlockedIndex,
    required this.onPlay,
    required this.onRetry,
  });

  final List<DropClip> clips;
  final DailyDropAudioState audio;
  final int unlockedIndex;
  final ValueChanged<int> onPlay;
  final ValueChanged<int> onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final (i, clip) in clips.indexed) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: _ClipButton(
              key: Key('clip-$i'),
              clip: clip,
              load: audio.loads[i],
              locked: i > unlockedIndex,
              current: i == unlockedIndex,
              playing: audio.playingIndex == i,
              onPlay: () => onPlay(i),
              onRetry: () => onRetry(i),
            ),
          ),
        ],
      ],
    );
  }
}

class _ClipButton extends StatelessWidget {
  const _ClipButton({
    super.key,
    required this.clip,
    required this.load,
    required this.locked,
    required this.current,
    required this.playing,
    required this.onPlay,
    required this.onRetry,
  });

  final DropClip clip;
  final ClipLoad load;
  final bool locked;
  final bool current;
  final bool playing;
  final VoidCallback onPlay;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final filled = current && !locked;
    final fg = filled ? t.ink : t.ink;

    final (VoidCallback? onTap, String action) = locked
        ? (null, 'locked')
        : switch (load) {
            ClipLoad.loading => (null, 'loading'),
            ClipLoad.error => (onRetry, 'failed to load, retry'),
            ClipLoad.ready => (onPlay, playing ? 'replay' : 'play'),
          };

    return ArcadePressable(
      semanticLabel: '${clip.label} clip, $action',
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          decoration: BoxDecoration(
            color: filled ? t.dailyDrop : t.surface,
            borderRadius: t.borderRadius,
            border: Border.all(
              color: locked ? t.inkMuted.withValues(alpha: 0.3) : t.dailyDrop,
              width: t.borderWidth,
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox.square(dimension: 28, child: _icon(fg)),
                const SizedBox(height: 4),
                Text(
                  clip.label.toUpperCase(),
                  style: context.arcadeText.headlineMedium!
                      .copyWith(color: fg)
                      .tabular,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _icon(Color color) {
    if (locked) return Icon(Icons.lock_outline, color: color, size: 28);
    return switch (load) {
      ClipLoad.loading => Padding(
        padding: const EdgeInsets.all(4),
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      ),
      ClipLoad.error => Icon(Icons.refresh_rounded, color: color, size: 28),
      ClipLoad.ready => Icon(
        playing ? Icons.graphic_eq_rounded : Icons.play_arrow_rounded,
        color: color,
        size: 28,
      ),
    };
  }
}
