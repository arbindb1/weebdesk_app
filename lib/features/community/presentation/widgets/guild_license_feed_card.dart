import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:tilt_shine_card/tilt_shine_card.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../passport/domain/guild_license_snapshot.dart';
import '../../../passport/presentation/widgets/guild_license_card.dart';
import '../../../passport/presentation/widgets/license_front.dart';

/// Design size of the license; feed cards scale it to the available width.
const double _kCardWidth = 320;
const double _kCardHeight = LicenseFace.height;

/// A shared Guild License inside a feed post, the post detail or the share
/// sheet. Touch tilt only: no gyro streams and no spin recognizer, so a
/// vertical [ListView] scroll is never blocked. The expand badge opens the
/// full inspector.
class GuildLicenseFeedCard extends StatelessWidget {
  const GuildLicenseFeedCard({
    super.key,
    required this.metadata,
    this.authorName,
  });

  final Map<String, dynamic> metadata;
  final String? authorName;

  @override
  Widget build(BuildContext context) {
    final snapshot = GuildLicenseSnapshot.fromMetadataJson(
      metadata,
      fallbackAuthorName: authorName,
    );
    return RepaintBoundary(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: AspectRatio(
            aspectRatio: _kCardWidth / _kCardHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Padding keeps the tilted corners and shadow inside the post.
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(
                    child: SizedBox(
                      width: _kCardWidth,
                      height: _kCardHeight,
                      child: GuildLicenseCard(
                        snapshot: snapshot,
                        enableFlip: false,
                        enableSensors: false,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: _InspectBadge(
                    onTap: () => showGuildLicenseInspector(context, snapshot),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InspectBadge extends StatelessWidget {
  const _InspectBadge({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Semantics(
      button: true,
      label: 'Inspect license in 3D',
      excludeSemantics: true,
      child: GestureDetector(
        key: const Key('guild-license-inspect'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: t.surface,
              shape: BoxShape.circle,
              border: t.outline,
              boxShadow: t.hardShadow,
            ),
            child: Icon(Icons.view_in_ar_rounded, size: 18, color: t.ink),
          ),
        ),
      ),
    );
  }
}

/// Full-screen darkened inspector: gyro and finger-drag tilt, swipe or button
/// to flip. The sensor listener lives only while this route is open.
Future<void> showGuildLicenseInspector(
  BuildContext context,
  GuildLicenseSnapshot snapshot,
) {
  return showGeneralDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: true,
    barrierLabel: 'Close',
    barrierColor: Colors.black.withValues(alpha: 0.85),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder: (_, _, _) => _Inspector(snapshot: snapshot),
  );
}

class _Inspector extends StatefulWidget {
  const _Inspector({required this.snapshot});

  final GuildLicenseSnapshot snapshot;

  @override
  State<_Inspector> createState() => _InspectorState();
}

class _InspectorState extends State<_Inspector> {
  final _controller = TiltShineController();

  /// Gyro only on phones; desktop and web fall back to touch/mouse.
  bool _sensors =
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSensorError(Object _) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _sensors) setState(() => _sensors = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Material(
      type: MaterialType.transparency,
      child: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 380),
                      child: GuildLicenseCard(
                        snapshot: widget.snapshot,
                        controller: _controller,
                        enableSensors: _sensors,
                        onSensorError: _onSensorError,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ListenableBuilder(
                      listenable: _controller,
                      builder: (context, _) => FilledButton.icon(
                        key: const Key('guild-inspector-flip'),
                        onPressed: _controller.flip,
                        icon: const Icon(Icons.flip_rounded),
                        label: Text(
                          _controller.showsBack ? 'Show front' : 'Show back',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: IconButton(
                key: const Key('guild-inspector-close'),
                tooltip: 'Close',
                color: t.surface,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
