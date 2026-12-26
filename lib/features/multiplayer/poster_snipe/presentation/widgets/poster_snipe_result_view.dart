import 'package:flutter/material.dart';

import '../../../../../app/theme/arcade_theme.dart';
import '../../../presentation/widgets/pvp_match_result_view.dart';
import '../../domain/poster_snipe_models.dart';

typedef PosterSnipeOutcome = PvpOutcome;

PvpOutcome posterSnipeOutcome(PosterSnipeMatchState s) =>
    pvpOutcome(s.settlement, s.myId);

/// Post-match settlement for Poster Snipe 1v1.
class PosterSnipeResultView extends StatelessWidget {
  const PosterSnipeResultView({super.key, required this.s});

  final PosterSnipeMatchState s;

  @override
  Widget build(BuildContext context) => PvpMatchResultView(
    room: s.room!,
    myId: s.myId,
    scores: s.scores,
    settlement: s.settlement,
    accent: context.arcade.posterSnipe,
  );
}
