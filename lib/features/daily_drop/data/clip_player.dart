import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

/// One opening-theme clip. Behind an interface so tests can count disposals.
abstract interface class ClipPlayer {
  /// Buffers [url]. Completes once the clip can play. Playback stops at
  /// [end], so a full opening theme can serve as a 1s/2s/4s clip.
  Future<void> load(String url, {Duration? end});

  /// Restarts from zero. Returns without waiting for playback to end.
  void replay();

  Future<void> pause();

  /// True while audible; false when paused or finished.
  Stream<bool> get audibleStream;

  Future<void> dispose();
}

typedef ClipPlayerFactory = ClipPlayer Function();

/// `just_audio` implementation.
///
/// With [end]: streams and clips (only the first seconds are fetched).
/// Without: uses a locally cached file when one exists, streaming on a miss.
class JustAudioClipPlayer implements ClipPlayer {
  final AudioPlayer _player = AudioPlayer();

  @override
  Future<void> load(String url, {Duration? end}) async {
    final uri = Uri.parse(url);
    final AudioSource source;
    if (end != null) {
      source = ClippingAudioSource(
        child: AudioSource.uri(uri),
        start: Duration.zero,
        end: end,
      );
    } else if (kIsWeb) {
      source = AudioSource.uri(uri);
    } else {
      // The lock-caching source writes to disk; unsupported on web. It is the
      // only built-in cache-then-stream source in just_audio, hence the ignore.
      // ignore: experimental_member_use
      source = LockCachingAudioSource(uri);
    }
    await _player.setAudioSource(source, preload: true);
  }

  @override
  void replay() {
    // play() completes when playback ends, so it is not awaited.
    _player.pause().then((_) => _player.seek(Duration.zero)).then((_) {
      _player.play();
    });
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Stream<bool> get audibleStream => _player.playerStateStream
      .map((s) => s.playing && s.processingState != ProcessingState.completed)
      .distinct();

  @override
  Future<void> dispose() => _player.dispose();
}

final clipPlayerFactoryProvider = Provider<ClipPlayerFactory>(
  (ref) => JustAudioClipPlayer.new,
);
