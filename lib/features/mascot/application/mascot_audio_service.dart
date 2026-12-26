import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

// Drop the exported Google Flow tracks into `assets/audio/mascot/`, add that
// folder to pubspec.yaml `flutter: assets:`, then fill [_assets] below with:
//   MascotAudioCue.wardrobeBgm -> 'assets/audio/mascot/wardrobe_bgm.mp3'
//   MascotAudioCue.equipItem   -> 'assets/audio/mascot/equip_item.mp3'
//   MascotAudioCue.unlockItem  -> 'assets/audio/mascot/unlock_item.mp3'
//   MascotAudioCue.rankUp      -> 'assets/audio/mascot/rank_up.mp3'

/// Moments in the mascot experience that can have a sound.
enum MascotAudioCue { wardrobeBgm, equipItem, unlockItem, rankUp }

/// Opt-in mascot audio. A cue with no mapped file is a silent no-op, and any
/// playback error is swallowed: sound is decoration and must never crash UI.
class MascotAudioService {
  MascotAudioService({Map<MascotAudioCue, String>? assets})
    : _assets = assets ?? _defaultAssets;

  static const Map<MascotAudioCue, String> _defaultAssets = {};

  final Map<MascotAudioCue, String> _assets;
  AudioPlayer? _player;

  bool hasAsset(MascotAudioCue cue) => _assets.containsKey(cue);

  Future<void> play(MascotAudioCue cue, {bool loop = false}) async {
    final asset = _assets[cue];
    if (asset == null) return;
    try {
      final player = _player ??= AudioPlayer();
      await player.setAsset(asset);
      await player.setLoopMode(loop ? LoopMode.one : LoopMode.off);
      unawaited(player.play());
    } catch (e) {
      debugPrint('MascotAudioService: $cue failed: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _player?.stop();
    } catch (_) {}
  }

  Future<void> dispose() async {
    final player = _player;
    _player = null;
    try {
      await player?.dispose();
    } catch (_) {}
  }
}
