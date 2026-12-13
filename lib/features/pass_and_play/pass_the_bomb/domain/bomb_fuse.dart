import 'dart:math';

/// How hard the bomb is panicking. [beat] is the gap between haptic ticks.
enum BombStage {
  calm(Duration(milliseconds: 1000), 'Ticking…'),
  fast(Duration(milliseconds: 500), 'Heating up!'),
  frantic(Duration(milliseconds: 250), 'PASS IT NOW!');

  const BombStage(this.beat, this.label);

  final Duration beat;
  final String label;
}

/// The hidden countdown of one round. Never show [remaining] to players.
class BombFuse {
  BombFuse(this.total) : remaining = total;

  factory BombFuse.random(Random random) => BombFuse(
    Duration(
      milliseconds:
          minDuration.inMilliseconds +
          random.nextInt(
            maxDuration.inMilliseconds - minDuration.inMilliseconds + 1,
          ),
    ),
  );

  static const Duration minDuration = Duration(seconds: 15);
  static const Duration maxDuration = Duration(seconds: 45);

  final Duration total;
  Duration remaining;

  void burn(Duration elapsed) => remaining -= elapsed;

  bool get isSpent => remaining <= Duration.zero;

  /// Frantic for the final 25% of the fuse.
  BombStage get stage {
    final left = remaining.inMicroseconds / total.inMicroseconds;
    if (left <= 0.25) return BombStage.frantic;
    if (left <= 0.6) return BombStage.fast;
    return BombStage.calm;
  }
}
