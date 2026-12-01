import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../../../core/ui/arcade_button.dart';
import '../../../../../core/ui/arcade_pressable.dart';

/// Quick-bet chips, a stepper capped at [budget], and the lock button.
class BidControls extends StatelessWidget {
  const BidControls({
    super.key,
    required this.bid,
    required this.budget,
    required this.lockedBid,
    required this.locked,
    required this.onChanged,
    required this.onLock,
  });

  final int bid;
  final int budget;
  final int? lockedBid;
  final bool locked;

  /// Receives the requested amount; the controller clamps it.
  final ValueChanged<int> onChanged;
  final VoidCallback onLock;

  @override
  Widget build(BuildContext context) {
    final shown = lockedBid ?? bid;

    VoidCallback? set(int amount) => locked ? null : () => onChanged(amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Row(
          spacing: 4,
          children: [
            Expanded(
              child: _Chip(label: '\$0', onTap: set(0)),
            ),
            for (final step in const [5, 10, 25])
              Expanded(
                child: _Chip(label: '+\$$step', onTap: set(bid + step)),
              ),
            Expanded(
              child: _Chip(label: 'ALL IN', onTap: set(budget)),
            ),
          ],
        ),
        Row(
          children: [
            _Chip(
              label: '−',
              semanticLabel: 'Lower bid',
              onTap: bid > 0 ? set(bid - 1) : null,
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                child: Text(
                  '\$$shown',
                  textAlign: TextAlign.center,
                  style: context.arcadeText.headlineLarge!.tabular,
                ),
              ),
            ),
            _Chip(
              label: '+',
              semanticLabel: 'Raise bid',
              onTap: bid < budget ? set(bid + 1) : null,
            ),
          ],
        ),
        ArcadeButton(
          label: locked ? 'LOCKED (\$$shown)' : 'LOCK BID (\$$shown)',
          icon: Icons.lock_rounded,
          accent: context.arcade.arena,
          onPressed: locked ? null : onLock,
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap, this.semanticLabel});

  final String label;
  final String? semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return ArcadePressable(
      semanticLabel: semanticLabel ?? label,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: t.surface,
          border: t.outline,
          borderRadius: t.pillRadius,
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: context.arcadeText.titleLarge),
          ),
        ),
      ),
    );
  }
}
