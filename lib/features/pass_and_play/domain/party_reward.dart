import 'package:flutter/foundation.dart';

import '../../../core/network/json.dart';

/// What the server granted for a finished party session.
@immutable
class PartyReward {
  const PartyReward({required this.xp, required this.coins});

  factory PartyReward.fromJson(Json json) => PartyReward(
    xp: jsonInt(json['xp_earned']),
    coins: jsonInt(json['coins_earned']),
  );

  final int xp;
  final int coins;
}
