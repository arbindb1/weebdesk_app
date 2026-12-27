import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/pass_and_play_repository.dart';
import '../domain/feud_board.dart';
import 'weeb_feud_fallback_questions.dart';

/// The boards for one match. [offline] means the bundled deck was used, which
/// has no Fast Money set.
@immutable
class WeebFeudLoad {
  const WeebFeudLoad(
    this.boards, {
    this.fastMoney = const [],
    this.offline = false,
  });

  final List<FeudBoard> boards;
  final List<FastMoneyQuestion> fastMoney;
  final bool offline;
}

class WeebFeudRepository {
  const WeebFeudRepository(this._api);

  final PassAndPlayRepository _api;

  /// Never throws: any failure or an empty deck falls back to the bundled one.
  Future<WeebFeudLoad> load(int rounds) async {
    try {
      final set = await _api.fetchFamilyFeudBoards(rounds: rounds);
      if (set.boards.isNotEmpty) {
        return WeebFeudLoad(set.boards, fastMoney: set.fastMoney);
      }
    } catch (error) {
      debugPrint('Weeb Feud boards unavailable: $error');
    }
    return WeebFeudLoad(weebFeudFallbackDeck(rounds, Random()), offline: true);
  }
}

final weebFeudRepositoryProvider = Provider<WeebFeudRepository>(
  (ref) => WeebFeudRepository(ref.watch(passAndPlayRepositoryProvider)),
);
