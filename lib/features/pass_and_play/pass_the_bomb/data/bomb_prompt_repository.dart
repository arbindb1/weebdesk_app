import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pass_and_play_repository.dart';
import '../domain/bomb_pack.dart';
import '../domain/bomb_prompt.dart';
import 'bomb_fallback_prompts.dart';

/// The prompts for one game. [offline] means the bundled deck was used.
@immutable
class BombPromptLoad {
  const BombPromptLoad(this.prompts, {this.offline = false});

  final List<BombPrompt> prompts;
  final bool offline;
}

/// The API with the bundled deck behind it. Neither call ever throws.
class BombPromptRepository {
  const BombPromptRepository(this._api);

  final PassAndPlayRepository _api;

  /// The server's maximum.
  static const int count = 30;

  Future<List<BombPack>> packs() async {
    try {
      final packs = await _api.fetchBombPacks();
      if (packs.isNotEmpty) return packs;
    } catch (error) {
      debugPrint('Bomb packs unavailable: $error');
    }
    return BombPack.defaults;
  }

  Future<BombPromptLoad> load(String pack) async {
    try {
      final prompts = await _api.fetchPassTheBombPrompts(
        pack: pack,
        count: count,
      );
      if (prompts.isNotEmpty) return BombPromptLoad(prompts);
    } catch (error) {
      debugPrint('Bomb prompts unavailable: $error');
    }
    return BombPromptLoad(bombFallbackDeck(pack), offline: true);
  }
}

final bombPromptRepositoryProvider = Provider<BombPromptRepository>(
  (ref) => BombPromptRepository(ref.watch(passAndPlayRepositoryProvider)),
);
