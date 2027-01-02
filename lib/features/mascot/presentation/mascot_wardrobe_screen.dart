import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/arcade_theme.dart';
import '../../../core/ui/arcade_error_card.dart';
import '../../../core/ui/arcade_screen_header.dart';
import '../../../core/ui/arcade_sheet.dart';
import '../../progression/application/progression_controller.dart';
import '../application/mascot_wardrobe_controller.dart';
import '../domain/mascot_models.dart';
import 'widgets/mascot_stage.dart';
import 'widgets/purchase_bar.dart';
import 'widgets/saved_looks_sheet.dart';
import 'widgets/slot_tab_bar.dart';
import 'widgets/wardrobe_item_card.dart';

/// Wardrobe Studio: try layers on the live mascot, wear them, buy new ones.
class MascotWardrobeScreen extends ConsumerStatefulWidget {
  const MascotWardrobeScreen({super.key});

  @override
  ConsumerState<MascotWardrobeScreen> createState() =>
      _MascotWardrobeScreenState();
}

class _MascotWardrobeScreenState extends ConsumerState<MascotWardrobeScreen> {
  MascotSlot _slot = MascotSlot.base;

  /// What to put back on when the hood goes up again.
  MascotItem? _lastHood;

  MascotWardrobeController get _wardrobe =>
      ref.read(mascotWardrobeProvider.notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // A try-on left over from the last visit is not carried in.
      _wardrobe
        ..resetPreview()
        ..refresh();
    });
  }

  /// What the mascot came with, for slots that are never really empty.
  String? get _emptyName => switch (_slot) {
    MascotSlot.hood => 'Controller Hood',
    MascotSlot.skin => 'Original',
    MascotSlot.footwear => 'Original',
    MascotSlot.gesture => 'Wave',
    MascotSlot.dye => 'Own Colour',
    MascotSlot.idle => 'Breathing',
    _ => null,
  };

  void _openLooks() => showArcadeSheet<void>(
    context,
    SavedLooksSheet(onWear: (look) async => _toast(await _wardrobe.wear(look))),
  );

  void _toast(String? message) {
    if (message == null || !mounted) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _equip(MascotItem? item) async =>
      _toast(await _wardrobe.equip(_slot, item));

  Future<void> _toggleHood(MascotItem hoodOff, MascotItem? worn) async {
    final down = worn?.slug == hoodOff.slug;
    if (!down) _lastHood = worn;
    _toast(await _wardrobe.equip(MascotSlot.hood, down ? _lastHood : hoodOff));
  }

  Future<void> _buy(MascotItem item) async {
    final error = await _wardrobe.buy(item);
    if (error == null) await HapticFeedback.heavyImpact();
    _toast(error);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final state = ref.watch(mascotWardrobeProvider);
    final snapshot = state.snapshot;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ArcadeScreenHeader(title: 'Wardrobe', accent: t.chronoDrop),
            Expanded(
              child: snapshot != null
                  ? _studio(state, snapshot)
                  : state.error != null
                  ? ArcadeErrorView(
                      message: state.error!,
                      accent: t.chronoDrop,
                      onRetry: _wardrobe.refresh,
                    )
                  : const Center(child: CircularProgressIndicator()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _studio(MascotWardrobeState state, MascotWardrobeSnapshot snapshot) {
    // The app-wide balance is the live one: matches and rewards change it.
    final progression = ref.watch(progressionControllerProvider);
    final coins = progression.coins;
    final level = math.max(progression.level, snapshot.level);
    final trying = state.previewItem;
    final metadata = snapshot.metadataByKey;

    final rarity =
        trying?.rarity ??
        snapshot.catalog
            .where((i) => i.assetKey == state.equipped[_slot])
            .firstOrNull
            ?.rarity ??
        MascotRarity.common;

    MascotItem? hood(String? key) => snapshot
        .itemsIn(MascotSlot.hood)
        .where((i) => i.assetKey == key)
        .firstOrNull;
    final hoodOff = hood('hood_off');

    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: (box.maxHeight * 0.38).clamp(130.0, 320.0),
            child: MascotStage(
              loadout: state.preview,
              rarity: rarity,
              coins: coins,
              metadataByKey: metadata,
              onResetPreview: trying == null ? null : _wardrobe.resetPreview,
              onOpenLooks: _openLooks,
              onToggleHood: hoodOff == null
                  ? null
                  : () => _toggleHood(
                      hoodOff,
                      hood(state.equipped[MascotSlot.hood]),
                    ),
            ),
          ),
          SlotTabBar(
            active: _slot,
            onSelected: (slot) => setState(() => _slot = slot),
          ),
          Expanded(
            child: Stack(
              children: [
                _grid(state, snapshot, level),
                Positioned.fill(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: AnimatedSwitcher(
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      transitionBuilder: (child, animation) => SlideTransition(
                        position: Tween(
                          begin: const Offset(0, 1),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                      child: trying == null
                          ? const SizedBox.shrink()
                          // Scrolls only when the text is very large.
                          : SingleChildScrollView(
                              key: ValueKey(trying.slug),
                              child: PurchaseBar(
                                item: trying,
                                coins: coins,
                                level: level,
                                busy: state.busy,
                                onBuy: () => _buy(trying),
                              ),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _grid(
    MascotWardrobeState state,
    MascotWardrobeSnapshot snapshot,
    int level,
  ) {
    final t = context.arcade;
    final worn = state.equipped[_slot];
    final items = <MascotItem?>[
      if (_slot.removable) null,
      ...snapshot.itemsIn(_slot),
    ];

    WardrobeItemStatus status(MascotItem? item) {
      if (item?.assetKey == worn) return WardrobeItemStatus.equipped;
      if (item == null || item.isOwned) return WardrobeItemStatus.owned;
      return level < item.unlockLevel
          ? WardrobeItemStatus.levelLocked
          : WardrobeItemStatus.buyable;
    }

    return GridView.builder(
      key: ValueKey('wardrobe-grid-${_slot.name}'),
      padding: EdgeInsets.fromLTRB(
        t.gutter,
        4,
        t.gutter,
        // Room to scroll the last row out from under the purchase bar.
        state.previewItem == null ? 16 : 180,
      ),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        mainAxisExtent: 92 + MediaQuery.textScalerOf(context).scale(32),
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return WardrobeItemCard(
          key: Key('wardrobe-item-${item?.slug ?? 'none'}'),
          item: item,
          emptyName: _emptyName ?? 'None',
          emptyLook: _emptyName == null
              ? null
              : MascotLoadout({
                  MascotSlot.base: 'base_classic',
                  if (_slot == MascotSlot.dye) MascotSlot.hood: 'hood_off',
                }),
          emptySlot: _slot,
          status: status(item),
          trying: item != null && item.slug == state.previewItem?.slug,
          onTap: () => item == null || item.isOwned
              ? _equip(item)
              : _wardrobe.tryOn(item),
        );
      },
    );
  }
}
