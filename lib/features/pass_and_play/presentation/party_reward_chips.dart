import 'package:flutter/material.dart';

import '../../../core/ui/arcade_pill_tag.dart';
import '../domain/party_reward.dart';

/// "+XX XP" and "+XX Coins". Draws nothing until the server has answered.
class PartyRewardChips extends StatelessWidget {
  const PartyRewardChips(this.reward, {super.key});

  final PartyReward? reward;

  @override
  Widget build(BuildContext context) {
    final reward = this.reward;
    if (reward == null) return const SizedBox.shrink();
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        ArcadePillTag('+${reward.xp} XP'),
        ArcadePillTag('+${reward.coins} Coins'),
      ],
    );
  }
}
