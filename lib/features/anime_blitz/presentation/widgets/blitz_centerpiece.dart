import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/blitz_controller.dart';
import '../../application/blitz_state.dart';
import 'blitz_audio_button.dart';
import 'blitz_quote_card.dart';

/// OP play button or quote card for the current question.
class BlitzCenterpiece extends ConsumerWidget {
  const BlitzCenterpiece({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(
      blitzControllerProvider.select(
        (s) => (q: s.current, phase: s.phase, playing: s.isAudioPlaying),
      ),
    );
    final q = s.q;
    if (q == null) return const SizedBox.shrink();

    final child = q.isAudio
        ? BlitzAudioButton(
            isPlaying: s.playing,
            onTap: s.phase == BlitzPhase.playing
                ? ref.read(blitzControllerProvider.notifier).replayClip
                : null,
          )
        : BlitzQuoteCard(
            quote: q.quote ?? '',
            speaker: q.speaker,
            imageUrl: q.imageUrl,
            showSpeaker: s.phase == BlitzPhase.reveal,
          );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: KeyedSubtree(key: ValueKey(q.id), child: child),
    );
  }
}
