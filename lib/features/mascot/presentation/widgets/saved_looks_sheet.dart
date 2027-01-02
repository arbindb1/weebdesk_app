import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_pressable.dart';
import '../../application/mascot_wardrobe_controller.dart';
import '../../application/saved_looks.dart';
import '../../domain/mascot_models.dart';
import 'mascot_avatar.dart';

/// Keeps whole outfits to change back to, or picks a surprise one.
class SavedLooksSheet extends ConsumerWidget {
  const SavedLooksSheet({super.key, required this.onWear});

  final ValueChanged<MascotLoadout> onWear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final text = context.arcadeText;
    final looks = ref.watch(savedLooksProvider);
    final snapshot = ref.watch(mascotWardrobeProvider).snapshot;
    final saved = ref.read(savedLooksProvider.notifier);
    final worn = snapshot?.loadout ?? MascotLoadout.starter;
    final full = looks.length >= SavedLooksController.limit;

    void wear(MascotLoadout look) {
      Navigator.of(context).pop();
      onWear(look);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Saved Looks', style: text.titleLarge!.copyWith(color: t.ink)),
        const SizedBox(height: 4),
        Text(
          full
              ? 'All ${SavedLooksController.limit} places are taken. Delete '
                    'one to save another.'
              : 'Keep up to ${SavedLooksController.limit} outfits on this '
                    'device. Tap one to wear it.',
          style: text.bodyMedium!.copyWith(color: t.inkMuted),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final side = (box.maxWidth - 20) / 3;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (i, look) in looks.indexed)
                  _LookTile(
                    key: Key('saved-look-$i'),
                    number: i + 1,
                    look: look,
                    side: side,
                    worn: look == worn,
                    onWear: () => wear(look),
                    onDelete: () => saved.remove(look),
                  ),
              ],
            );
          },
        ),
        if (looks.isNotEmpty) const SizedBox(height: 16),
        _SheetButton(
          key: const Key('save-look'),
          icon: Icons.bookmark_add_rounded,
          label: looks.contains(worn) ? 'This look is saved' : 'Save this look',
          fill: t.dailyDrop,
          onTap: full || looks.contains(worn) ? null : () => saved.save(worn),
        ),
        const SizedBox(height: 10),
        _SheetButton(
          key: const Key('shuffle-look'),
          icon: Icons.shuffle_rounded,
          label: 'Surprise me',
          fill: t.chronoDrop,
          onTap: snapshot == null
              ? null
              : () => wear(shuffledLook(snapshot, math.Random())),
        ),
      ],
    );
  }
}

class _LookTile extends StatelessWidget {
  const _LookTile({
    super.key,
    required this.number,
    required this.look,
    required this.side,
    required this.worn,
    required this.onWear,
    required this.onDelete,
  });

  final int number;
  final MascotLoadout look;
  final double side;
  final bool worn;
  final VoidCallback onWear;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return SizedBox(
      width: side,
      child: Column(
        children: [
          ArcadePressable(
            semanticLabel: 'Look $number${worn ? ', wearing it' : ''}',
            onTap: onWear,
            child: Container(
              width: side,
              height: side,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: worn ? t.blindRank : t.surface,
                borderRadius: BorderRadius.circular(14),
                border: t.outline,
              ),
              child: MascotAvatar(loadout: look, size: side - 16),
            ),
          ),
          IconButton(
            key: Key('delete-look-$number'),
            tooltip: 'Delete look $number',
            icon: Icon(Icons.delete_outline_rounded, color: t.inkMuted),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _SheetButton extends StatelessWidget {
  const _SheetButton({
    super.key,
    required this.icon,
    required this.label,
    required this.fill,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color fill;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ArcadePressable(
      semanticLabel: label,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: onTap == null ? t.divider : fill,
          borderRadius: t.borderRadius,
          border: t.outline,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            Icon(icon, color: t.ink),
            Flexible(
              child: Text(
                label,
                style: context.arcadeText.labelLarge!.copyWith(color: t.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
