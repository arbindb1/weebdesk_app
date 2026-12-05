import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/sharing/share_card_frame.dart';
import '../../../../core/ui/arcade_button.dart';
import '../../../blind_rank/presentation/widgets/card_export_buttons.dart';
import '../../domain/poster_snipe_result.dart';
import 'poster_share_card.dart';

/// Collapsed by default: the share card preview with Save + Share.
class PosterShareSection extends StatefulWidget {
  const PosterShareSection({super.key, required this.result});

  final PosterSnipeResult result;

  @override
  State<PosterShareSection> createState() => _PosterShareSectionState();
}

class _PosterShareSectionState extends State<PosterShareSection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final card = PosterShareCard(result: widget.result);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArcadeButton(
          key: const Key('poster-share-toggle'),
          label: _open ? 'Hide share card' : 'Share card',
          icon: _open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
          accent: t.posterSnipe,
          variant: ArcadeButtonVariant.outline,
          onPressed: () => setState(() => _open = !_open),
        ),
        if (_open) ...[
          const SizedBox(height: 16),
          Center(
            child: SizedBox(
              height: 420,
              child: AspectRatio(
                aspectRatio: 9 / 16,
                child: Container(
                  foregroundDecoration: BoxDecoration(
                    borderRadius: t.borderRadius,
                    border: t.outline,
                  ),
                  decoration: BoxDecoration(borderRadius: t.borderRadius),
                  clipBehavior: Clip.antiAlias,
                  child: FittedBox(child: ShareCardFrame(child: card)),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          CardExportButtons(
            card: card,
            filePrefix: 'poster_snipe',
            accent: t.posterSnipe,
          ),
        ],
      ],
    );
  }
}
