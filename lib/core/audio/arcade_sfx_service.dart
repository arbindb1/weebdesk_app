import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../storage/arcade_state/arcade_state_repository.dart';

enum ArcadeSound {
  tap('tap'),
  win('win'),
  lose('lose'),
  redFlag('red_flag');

  const ArcadeSound(this.file);

  final String file;

  String get asset => 'assets/sfx/$file.mp3';
}

/// Fire-and-forget sound effects. Sound is optional: a missing file or audio
/// plugin never surfaces an error.
class ArcadeSfxService {
  ArcadeSfxService({required bool Function() isMuted}) : _isMuted = isMuted;

  final bool Function() _isMuted;
  final Map<ArcadeSound, AudioPlayer> _players = {};

  void preload() => ArcadeSound.values.forEach(_load);

  void play(ArcadeSound sound) => _guard(() {
    if (_isMuted()) return;
    final player = _players[sound];
    if (player == null) return;
    unawaited(player.seek(Duration.zero));
    unawaited(player.play());
  });

  void dispose() {
    for (final player in _players.values) {
      _guard(() => unawaited(player.dispose()));
    }
    _players.clear();
  }

  void _load(ArcadeSound sound) => _guard(() {
    // No audio focus or interruption handling: a click must not pause the
    // user's music.
    final player = AudioPlayer(
      handleInterruptions: false,
      handleAudioSessionActivation: false,
    );
    _players[sound] = player;
    unawaited(player.setAsset(sound.asset));
  });

  /// Swallows both synchronous throws and failures of unawaited futures.
  static void _guard(void Function() body) {
    runZonedGuarded(body, (_, _) {});
  }
}

/// Persisted "sound effects off" switch.
class SfxMutedController extends Notifier<bool> {
  @override
  bool build() => ref.watch(arcadeStateRepositoryProvider).sfxMuted;

  Future<void> toggle() async {
    state = !state;
    await ref.read(arcadeStateRepositoryProvider).setSfxMuted(state);
  }
}

final sfxMutedProvider = NotifierProvider<SfxMutedController, bool>(
  SfxMutedController.new,
);

final arcadeSfxServiceProvider = Provider<ArcadeSfxService>((ref) {
  final service = ArcadeSfxService(isMuted: () => ref.read(sfxMutedProvider))
    ..preload();
  ref.onDispose(service.dispose);
  return service;
});

/// For widgets that are not Riverpod consumers. Silent when there is no
/// [ProviderScope] above [context].
void playArcadeSfx(BuildContext context, ArcadeSound sound) {
  try {
    ProviderScope.containerOf(
      context,
      listen: false,
    ).read(arcadeSfxServiceProvider).play(sound);
  } catch (_) {
    // Sound is decoration; never block the tap.
  }
}
