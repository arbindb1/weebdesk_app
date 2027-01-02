import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mascot_repository.dart';
import '../domain/mascot_models.dart';

/// Whole outfits kept on this device, to change back to in one tap.
class SavedLooksController extends Notifier<List<MascotLoadout>> {
  static const int limit = 6;

  MascotRepository get _repo => ref.read(mascotRepositoryProvider);

  @override
  List<MascotLoadout> build() => _repo.readLooks();

  Future<void> save(MascotLoadout look) async {
    if (state.length >= limit || state.contains(look)) return;
    await _set([...state, look]);
  }

  Future<void> remove(MascotLoadout look) => _set([
    for (final saved in state)
      if (saved != look) saved,
  ]);

  Future<void> _set(List<MascotLoadout> looks) async {
    state = looks;
    await _repo.writeLooks(looks);
  }
}

final savedLooksProvider =
    NotifierProvider<SavedLooksController, List<MascotLoadout>>(
      SavedLooksController.new,
    );

/// A surprise look from what the player owns. The skin tone is left alone:
/// it is who the mascot is, not what it wears.
MascotLoadout shuffledLook(
  MascotWardrobeSnapshot snapshot,
  math.Random random,
) {
  var look = snapshot.loadout;
  for (final slot in MascotSlot.values) {
    if (slot == MascotSlot.skin) continue;
    final owned = [
      for (final item in snapshot.itemsIn(slot))
        if (item.isOwned) item.assetKey,
    ];
    if (owned.isEmpty) continue;
    // Not everything at once: extras are left off now and then.
    final bare = switch (slot) {
      MascotSlot.face || MascotSlot.headwear || MascotSlot.accessory => 0.45,
      MascotSlot.eyes || MascotSlot.dye || MascotSlot.aura => 0.4,
      MascotSlot.hood || MascotSlot.gesture || MascotSlot.footwear => 0.2,
      _ => 0.0,
    };
    look = look.withSlot(
      slot,
      random.nextDouble() < bare ? null : owned[random.nextInt(owned.length)],
    );
  }
  return look;
}
