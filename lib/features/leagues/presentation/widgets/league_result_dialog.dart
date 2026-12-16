import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../../core/ui/arcade_tile.dart';
import '../../application/league_controller.dart';
import '../../domain/league_models.dart';
import '../league_tier_style.dart';

/// Last week's settlement with the claim button. Cannot be dismissed while
/// the claim is in flight.
class LeagueResultDialog extends ConsumerStatefulWidget {
  const LeagueResultDialog({super.key, required this.result});

  final UnclaimedLeagueResult result;

  @override
  ConsumerState<LeagueResultDialog> createState() => _LeagueResultDialogState();
}

class _LeagueResultDialogState extends ConsumerState<LeagueResultDialog> {
  bool _claiming = false;
  String? _error;

  Future<void> _claim() async {
    if (_claiming) return;
    setState(() {
      _claiming = true;
      _error = null;
    });
    try {
      await ref.read(leagueControllerProvider.notifier).claimReward();
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _claiming = false;
        _error = apiErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final result = widget.result;
    final (icon, title, fill) = switch (result.outcome) {
      LeagueOutcome.promoted => (
        Icons.rocket_launch_rounded,
        'PROMOTED!',
        t.blindRank,
      ),
      LeagueOutcome.stayed => (Icons.shield_rounded, 'RANK HELD', t.dailyDrop),
      LeagueOutcome.demoted => (
        Icons.trending_down_rounded,
        'DEMOTED',
        t.redFlag,
      ),
    };

    return PopScope(
      canPop: !_claiming,
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: SingleChildScrollView(
            child: ArcadeTile(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Weekly League Result',
                    textAlign: TextAlign.center,
                    style: text.labelSmall,
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: fill,
                        shape: BoxShape.circle,
                        border: t.outline,
                      ),
                      child: Icon(icon, size: 36, color: t.ink),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: text.headlineLarge,
                  ),
                  const SizedBox(height: 16),
                  _TierTransition(
                    from: result.previousTier,
                    to: result.newTier,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _Badge(
                        label: '#${result.finalRank}',
                        icon: Icons.leaderboard_rounded,
                        fill: t.surface,
                      ),
                      _Badge(
                        label: '+${result.rewardCoins} Coins',
                        icon: Icons.paid_rounded,
                        fill: t.dailyDrop,
                      ),
                    ],
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: text.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: 16),
                  ArcadeButton(
                    key: const Key('claim-league-reward'),
                    label: 'Claim Reward',
                    accent: t.connections,
                    loading: _claiming,
                    onPressed: _claim,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TierTransition extends StatelessWidget {
  const _TierTransition({required this.from, required this.to});

  final int from;
  final int to;

  @override
  Widget build(BuildContext context) {
    Widget tier(int level) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        LeagueEmblem(level: level, size: 48),
        Text(leagueTierName(level), style: context.arcadeText.titleSmall),
      ],
    );

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          tier(from),
          if (to != from) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Icon(
                Icons.arrow_forward_rounded,
                color: context.arcade.ink,
                semanticLabel: 'to',
              ),
            ),
            tier(to),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.icon, required this.fill});

  final String label;
  final IconData icon;
  final Color fill;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: t.pillRadius,
        border: t.outline,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: t.ink),
          const SizedBox(width: 6),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: context.arcadeText.labelLarge!.tabular),
            ),
          ),
        ],
      ),
    );
  }
}
