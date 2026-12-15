import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/arcade_state/arcade_state_repository.dart';

/// The player's chosen Anime Archetype title; null means "use the default".
class GuildArchetypeController extends Notifier<String?> {
  @override
  String? build() => ref.watch(arcadeStateRepositoryProvider).guildArchetype;

  Future<void> choose(String title) async {
    state = title;
    await ref.read(arcadeStateRepositoryProvider).setGuildArchetype(title);
  }
}

final guildArchetypeProvider =
    NotifierProvider<GuildArchetypeController, String?>(
      GuildArchetypeController.new,
    );
