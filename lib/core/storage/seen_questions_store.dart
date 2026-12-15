import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import 'hive_boxes.dart';

/// Remembers the last [cap] question/card ids shown per game, so the server
/// can be asked to skip them (`exclude_ids`) and rounds stay fresh across
/// sessions. Persisted in the identity Hive box; never throws.
class SeenQuestionsStore {
  const SeenQuestionsStore();

  static const int cap = 100;
  static const String _prefix = 'seen_ids_';

  /// Game keys.
  static const String wouldYouRather = 'would_you_rather';
  static const String bomb = 'pass_the_bomb';
  static const String charades = 'forehead_charades';
  static const String weebFeud = 'weeb_feud';
  static const String blitz = 'anime_blitz';

  Box<String>? get _box =>
      Hive.isBoxOpen(HiveBoxes.identity)
      ? Hive.box<String>(HiveBoxes.identity)
      : null;

  List<String> seen(String game) {
    final raw = _box?.get('$_prefix$game');
    if (raw == null || raw.isEmpty) return const [];
    return raw.split(',');
  }

  /// Comma-separated ids for the `exclude_ids` query parameter, or null.
  String? excludeParam(String game) {
    final ids = seen(game);
    return ids.isEmpty ? null : ids.join(',');
  }

  void record(String game, Object id) {
    final box = _box;
    if (box == null) return;
    final ids = seen(game).where((e) => e != '$id').toList()..add('$id');
    final kept = ids.length > cap ? ids.sublist(ids.length - cap) : ids;
    box.put('$_prefix$game', kept.join(','));
  }

  /// Called when the server has nothing left that is unseen.
  void clear(String game) => _box?.delete('$_prefix$game');
}

final seenQuestionsStoreProvider = Provider<SeenQuestionsStore>(
  (ref) => const SeenQuestionsStore(),
);

extension SeenQuestionsFetch on SeenQuestionsStore {
  /// Runs [fetch] with the seen ids excluded. When that leaves nothing, the
  /// game is exhausted: the seen list is cleared and [fetch] runs again.
  Future<List<T>> fetchUnseen<T>(
    String game,
    Future<List<T>> Function(String? excludeIds) fetch,
  ) async {
    final exclude = excludeParam(game);
    final fresh = await fetch(exclude);
    if (fresh.isNotEmpty || exclude == null) return fresh;
    clear(game);
    return fetch(null);
  }
}
