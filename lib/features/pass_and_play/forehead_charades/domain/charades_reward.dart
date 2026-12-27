import 'package:flutter/foundation.dart';

import '../../../../core/network/json.dart';

/// What the server granted for a finished round.
@immutable
class CharadesReward {
  const CharadesReward({required this.xp, required this.coins});

  factory CharadesReward.fromJson(Json json) => CharadesReward(
    xp: jsonInt(json['xp_earned']),
    coins: jsonInt(json['coins_earned']),
  );

  final int xp;
  final int coins;
}
