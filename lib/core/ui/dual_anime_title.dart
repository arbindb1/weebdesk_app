import 'package:flutter/material.dart';

/// The Japanese (native/romaji) line to show under [primary], or null when
/// there is nothing worth showing: empty, or the same text ignoring case.
String? secondaryAnimeTitle(String primary, String? secondary) {
  final second = secondary?.trim();
  if (second == null || second.isEmpty) return null;
  if (second.toLowerCase() == primary.trim().toLowerCase()) return null;
  return second;
}

/// English title with the Japanese title subtly underneath.
class DualAnimeTitle extends StatelessWidget {
  const DualAnimeTitle({
    super.key,
    required this.english,
    this.japanese,
    this.primaryStyle,
    this.secondaryStyle,
    this.textAlign = TextAlign.center,
    this.primaryMaxLines = 2,
  });

  final String english;
  final String? japanese;
  final TextStyle? primaryStyle;
  final TextStyle? secondaryStyle;
  final TextAlign textAlign;
  final int primaryMaxLines;

  @override
  Widget build(BuildContext context) {
    final base = primaryStyle ?? DefaultTextStyle.of(context).style;
    final second = secondaryAnimeTitle(english, japanese);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: switch (textAlign) {
        TextAlign.start || TextAlign.left => CrossAxisAlignment.start,
        TextAlign.end || TextAlign.right => CrossAxisAlignment.end,
        _ => CrossAxisAlignment.center,
      },
      children: [
        Text(
          english,
          textAlign: textAlign,
          maxLines: primaryMaxLines,
          overflow: TextOverflow.ellipsis,
          style: base,
        ),
        if (second != null)
          Text(
            second,
            textAlign: textAlign,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                secondaryStyle ??
                base.copyWith(
                  fontSize: (base.fontSize ?? 14) * 0.78,
                  fontWeight: FontWeight.w500,
                  color: base.color?.withValues(alpha: 0.6),
                ),
          ),
      ],
    );
  }
}
