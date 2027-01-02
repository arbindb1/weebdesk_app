import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../progression/application/progression_controller.dart';
import '../data/mascot_repository.dart';
import '../domain/mascot_models.dart';

@immutable
class MascotWardrobeState {
  const MascotWardrobeState({
    this.snapshot,
    this.previewItem,
    this.error,
    this.busy = false,
  });

  final MascotWardrobeSnapshot? snapshot;

  /// An unowned item being tried on. Never saved.
  final MascotItem? previewItem;

  /// Why the last refresh failed. [snapshot] is then the saved copy.
  final String? error;

  /// True while an equip or a purchase is in flight.
  final bool busy;

  MascotLoadout get equipped => snapshot?.loadout ?? MascotLoadout.starter;

  /// What the stage shows: [equipped] plus the item being tried on.
  MascotLoadout get preview {
    final item = previewItem;
    return item == null
        ? equipped
        : equipped.withSlot(item.slot, item.assetKey);
  }
}

/// The catalog, the equipped layers and the try-on preview. Mutations are
/// pushed into [progressionControllerProvider] so the license updates at once.
class MascotWardrobeController extends Notifier<MascotWardrobeState> {
  Future<void>? _refreshing;

  /// Bumped by every change, so a slower fetch cannot undo it.
  int _revision = 0;

  MascotRepository get _repo => ref.read(mascotRepositoryProvider);

  ProgressionController get _progression =>
      ref.read(progressionControllerProvider.notifier);

  @override
  MascotWardrobeState build() =>
      MascotWardrobeState(snapshot: _repo.readCache());

  /// Re-fetches `/mascot/wardrobe`. Keeps the cached snapshot on failure.
  Future<void> refresh() =>
      _refreshing ??= _fetch().whenComplete(() => _refreshing = null);

  Future<void> _fetch() async {
    final started = _revision;
    try {
      final fresh = await _repo.fetchWardrobe();
      if (started != _revision) return;
      _emit(snapshot: fresh);
      await _repo.writeCache(fresh);
      await _progression.applyWardrobe(
        coins: fresh.coins,
        loadout: fresh.loadout,
      );
    } catch (e) {
      debugPrint('Wardrobe refresh failed: $e');
      _emit(error: apiErrorMessage(e));
    }
  }

  void tryOn(MascotItem item) => _emit(previewItem: () => item);

  void resetPreview() => _emit(previewItem: () => null);

  /// Wears an owned [item] in [slot], or takes the layer off when null.
  /// Returns a message when it did not happen.
  Future<String?> equip(MascotSlot slot, MascotItem? item) async {
    if (state.snapshot?.loadout[slot] == item?.assetKey) {
      resetPreview();
      return null;
    }
    return _change({slot: item});
  }

  /// Puts on a whole [look] at once. Layers the player does not own stay as
  /// they are. Returns a message when it did not happen.
  Future<String?> wear(MascotLoadout look) async {
    final now = state.snapshot;
    if (now == null) return null;
    final owned = {
      for (final item in now.catalog)
        if (item.isOwned) item.assetKey: item,
    };
    final changes = <MascotSlot, MascotItem?>{
      for (final slot in MascotSlot.values)
        if (look[slot] != now.loadout[slot] &&
            (look[slot] == null
                ? slot.removable
                : owned.containsKey(look[slot])))
          slot: owned[look[slot]],
    };
    if (changes.isEmpty) {
      resetPreview();
      return null;
    }
    return _change(changes);
  }

  Future<String?> _change(Map<MascotSlot, MascotItem?> changes) async {
    final before = state.snapshot;
    if (before == null || state.busy) return null;

    _revision++;
    // Shown at once; rolled back if the server refuses.
    _emit(
      snapshot: before.copyWith(
        loadout: MascotLoadout({
          ...before.loadout.layers,
          for (final MapEntry(:key, :value) in changes.entries)
            key: value?.assetKey,
        }),
      ),
      previewItem: () => null,
      busy: true,
    );
    try {
      final loadout = await _repo.updateLoadout({
        for (final MapEntry(:key, :value) in changes.entries)
          key.name: value?.slug,
      });
      final saved = state.snapshot!.copyWith(loadout: loadout);
      _emit(snapshot: saved, busy: false);
      await _repo.writeCache(saved);
      await _progression.applyWardrobe(loadout: loadout);
      return null;
    } catch (e) {
      debugPrint('Equip failed: $e');
      _emit(snapshot: before, busy: false);
      return apiErrorMessage(e);
    }
  }

  /// Unlocks [item] with coins and wears it. Returns a message on failure.
  Future<String?> buy(MascotItem item) async {
    final before = state.snapshot;
    if (before == null || state.busy) return 'Still saving. Try again.';

    _revision++;
    _emit(busy: true);
    try {
      final result = await _repo.unlockItem(itemSlug: item.slug);
      final saved = before.copyWith(
        coins: result.coins,
        loadout: result.loadout,
        catalog: [
          for (final row in before.catalog)
            row.slug == item.slug ? row.copyWith(isOwned: true) : row,
        ],
      );
      _emit(snapshot: saved, previewItem: () => null, busy: false);
      await _repo.writeCache(saved);
      await _progression.applyWardrobe(
        coins: result.coins,
        loadout: result.loadout,
      );
      return null;
    } catch (e) {
      debugPrint('Unlock failed: $e');
      _emit(busy: false);
      // The server may know better: already owned, price changed, and so on.
      await refresh();
      return apiErrorMessage(e);
    }
  }

  /// [error] is replaced on every call; the rest is kept unless given.
  void _emit({
    MascotWardrobeSnapshot? snapshot,
    ValueGetter<MascotItem?>? previewItem,
    String? error,
    bool? busy,
  }) => state = MascotWardrobeState(
    snapshot: snapshot ?? state.snapshot,
    previewItem: previewItem == null ? state.previewItem : previewItem(),
    error: error,
    busy: busy ?? state.busy,
  );
}

final mascotWardrobeProvider =
    NotifierProvider<MascotWardrobeController, MascotWardrobeState>(
      MascotWardrobeController.new,
    );
