import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/multiplayer_repository.dart';
import '../data/reverb_client.dart';

/// One shared socket for the multiplayer screens; closed when none listen.
final reverbClientProvider = Provider.autoDispose<ReverbClient>((ref) {
  final repo = ref.watch(multiplayerRepositoryProvider);
  final client = ReverbClient(
    authorize: (socketId, channel) =>
        repo.authorizeChannel(socketId: socketId, channelName: channel),
  );
  ref.onDispose(client.dispose);
  return client;
});
