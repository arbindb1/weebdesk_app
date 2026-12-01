import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../application/real_or_fake_controller.dart';

/// 9:16 share card: the streak and the title that ended the run.
class RealOrFakeResultCard extends StatelessWidget {
  const RealOrFakeResultCard({super.key, required this.run});

  final RealOrFakeState run;

  @override
  Widget build(BuildContext context) {
    final text = context.arcadeText;

    return Padding(
      padding: ShareCardFrame.contentPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('REAL OR FAKE', style: text.titleLarge),
          Text('LIGHT NOVEL TITLES', style: text.labelMedium),
          const Spacer(),
          Text(
            run.isNewBest ? 'NEW BEST STREAK' : 'STREAK',
            style: text.labelMedium,
          ),
          Text(
            '${run.streak}',
            style: text.displayLarge!.copyWith(fontSize: 120).tabular,
          ),
          Text('PERSONAL BEST ${run.best}', style: text.labelMedium!.tabular),
          const Spacer(),
          Text(
            run.cleared ? 'CLEARED THE DECK ON' : 'ENDED ON',
            style: text.labelMedium,
          ),
          const SizedBox(height: 8),
          // The verdict is left off so friends can still guess it.
          Text(
            run.current.title,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: text.headlineSmall,
          ),
        ],
      ),
    );
  }
}
