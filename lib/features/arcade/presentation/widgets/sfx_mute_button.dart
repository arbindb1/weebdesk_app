import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/audio/arcade_sfx_service.dart';
import '../../../../core/ui/arcade_icon_tile.dart';

/// Toggles sound effects on or off.
class SfxMuteButton extends ConsumerWidget {
  const SfxMuteButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = ref.watch(sfxMutedProvider);
    return ArcadeIconTile(
      icon: muted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
      label: muted ? 'Unmute sound effects' : 'Mute sound effects',
      accent: context.arcade.surface,
      onTap: () => ref.read(sfxMutedProvider.notifier).toggle(),
    );
  }
}
