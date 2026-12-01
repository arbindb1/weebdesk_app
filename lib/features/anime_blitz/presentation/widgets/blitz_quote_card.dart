import 'package:flutter/material.dart';

import '../../../../core/ui/arcade_art.dart';

import '../../../../app/theme/arcade_theme.dart';

/// Bold quote; the speaker appears only once the answer is revealed.
class BlitzQuoteCard extends StatelessWidget {
  const BlitzQuoteCard({
    super.key,
    required this.quote,
    this.speaker,
    this.imageUrl,
    this.showSpeaker = false,
  });

  final String quote;
  final String? speaker;
  final String? imageUrl;
  final bool showSpeaker;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: t.borderRadius,
        border: t.outline,
        boxShadow: t.hardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (imageUrl != null)
            ArcadeArt(url: imageUrl, width: 120, height: 150)
          else
            Icon(Icons.format_quote_rounded, size: 40, color: t.emojiPlot),
          const SizedBox(height: 4),
          Text(quote, textAlign: TextAlign.center, style: text.headlineMedium),
          const SizedBox(height: 12),
          AnimatedOpacity(
            opacity: showSpeaker && speaker != null ? 1 : 0,
            duration: const Duration(milliseconds: 150),
            child: Text(
              '— ${speaker ?? ''}',
              style: text.titleMedium!.copyWith(color: t.inkMuted),
            ),
          ),
        ],
      ),
    );
  }
}
