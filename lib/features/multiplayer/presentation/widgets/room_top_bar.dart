import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_icon_tile.dart';
import '../../data/reverb_client.dart';

/// Room code pill (tap to copy), live socket status and a Leave button.
class RoomTopBar extends StatelessWidget {
  const RoomTopBar({
    super.key,
    required this.code,
    required this.connection,
    required this.onLeave,
    this.onShare,
  });

  final String code;
  final ReverbConnectionState connection;
  final VoidCallback onLeave;

  /// Shares an invite link; the button is hidden when null.
  final VoidCallback? onShare;

  Future<void> _copy(BuildContext context) async {
    HapticFeedback.lightImpact();
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Room code $code copied'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final live = connection == ReverbConnectionState.connected;
    final dot = live ? t.blindRank : t.connections;
    return Padding(
      padding: EdgeInsets.fromLTRB(t.gutter, 12, t.gutter, 8),
      child: Row(
        spacing: 12,
        children: [
          Semantics(
            button: true,
            label: 'Room code $code. Tap to copy.',
            child: GestureDetector(
              onTap: () => _copy(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: t.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: t.ink, width: t.borderWidth),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Text(
                      code,
                      style: text.titleMedium!.copyWith(
                        color: t.ink,
                        letterSpacing: 4,
                      ),
                    ),
                    Icon(Icons.copy_rounded, size: 16, color: t.inkMuted),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Row(
              spacing: 6,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                ),
                Flexible(
                  child: Text(
                    live ? 'Live' : 'Reconnecting',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelMedium!.copyWith(color: t.inkMuted),
                  ),
                ),
              ],
            ),
          ),
          if (onShare != null)
            ArcadeIconTile(
              icon: Icons.ios_share_rounded,
              label: 'Share invite',
              accent: t.malClash,
              onTap: onShare,
            ),
          ArcadeIconTile(
            icon: Icons.logout_rounded,
            label: 'Leave room',
            accent: t.redFlag,
            onTap: onLeave,
          ),
        ],
      ),
    );
  }
}
