import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/multiplayer_repository.dart';
import '../domain/multiplayer_models.dart';

/// The unfinished room this player is still part of, if any.
final activeRoomProvider = FutureProvider.autoDispose<GameRoom?>(
  (ref) => ref.watch(multiplayerRepositoryProvider).fetchActiveRoom(),
);
