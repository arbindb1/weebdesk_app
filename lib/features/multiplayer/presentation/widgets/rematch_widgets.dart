import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../application/rematch_controller.dart';
import '../room_routes.dart';

/// Requests (or accepts) a rematch and replaces this route with the new lobby,
/// so Back returns to the hub rather than the finished match.
Future<void> _rematch(BuildContext context, WidgetRef ref, String code) async {
  final result = await ref
      .read(rematchControllerProvider(code).notifier)
      .request();
  if (!context.mounted) return;
  final room = result.room;
  if (room != null) {
    context.pushReplacement(multiplayerRoomPath(room.code));
  } else if (result.error != null) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(result.error!)));
  }
}

/// Animated "[Name] wants a rematch!" banner; collapses when no offer.
class RematchBanner extends ConsumerWidget {
  const RematchBanner({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(rematchControllerProvider(code));
    final offer = s.offer;
    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: offer == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _OfferCard(
                name: offer.offeredByName,
                busy: s.busy,
                onAccept: () => _rematch(context, ref, code),
              ),
            ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.name,
    required this.busy,
    required this.onAccept,
  });

  final String name;
  final bool busy;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.dailyDrop,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        spacing: 10,
        children: [
          Text(
            '$name wants a rematch! (Friendly)',
            textAlign: TextAlign.center,
            style: text.titleSmall!.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w800,
            ),
          ),
          _Pulse(
            child: SizedBox(
              width: double.infinity,
              child: ArcadeButton(
                label: 'Accept Rematch',
                icon: Icons.replay_rounded,
                accent: t.surface,
                loading: busy,
                onPressed: busy ? null : onAccept,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});

  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _c.repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    return ScaleTransition(
      scale: Tween(
        begin: 1.0,
        end: 1.04,
      ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
      child: widget.child,
    );
  }
}

/// Primary Rematch / Accept Rematch button with the ranked-to-friendly note.
class RematchButton extends ConsumerWidget {
  const RematchButton({super.key, required this.code, required this.isRanked});

  final String code;
  final bool isRanked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.arcade;
    final s = ref.watch(rematchControllerProvider(code));
    final hasOffer = s.offer != null;
    return Column(
      spacing: 4,
      children: [
        SizedBox(
          width: double.infinity,
          child: ArcadeButton(
            label: hasOffer ? 'Accept Rematch' : 'Rematch',
            icon: Icons.replay_rounded,
            accent: t.blindRank,
            loading: s.busy,
            onPressed: s.busy ? null : () => _rematch(context, ref, code),
          ),
        ),
        if (isRanked)
          Text(
            'Unranked Friendly',
            style: context.arcadeText.labelMedium!.copyWith(color: t.inkMuted),
          ),
      ],
    );
  }
}
