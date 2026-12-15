import 'package:flutter/material.dart';

import '../../../../app/theme/arcade_theme.dart';
import '../../../../core/network/json.dart';
import '../../domain/share_post_type.dart';

/// Embedded mini-card for a shared post: used in the feed, the detail screen
/// and the share sheet preview, all driven by the post's `metadata`.
class SharedPostCard extends StatelessWidget {
  const SharedPostCard({super.key, required this.type, required this.metadata});

  final SharePostType type;
  final Json metadata;

  @override
  Widget build(BuildContext context) {
    return switch (type) {
      SharePostType.guildLicense => _LicenseMini(metadata),
      SharePostType.redFlagReport => _RedFlagMini(metadata),
      SharePostType.gameResult => _GameResultMini(metadata),
    };
  }
}

String _str(Object? v, [String fallback = '']) {
  final s = v?.toString().trim() ?? '';
  return s.isEmpty ? fallback : s;
}

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

class _MiniFrame extends StatelessWidget {
  const _MiniFrame({required this.color, required this.child});

  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: t.outline,
      ),
      child: child,
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label, {required this.size});

  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    return Container(
      constraints: BoxConstraints(minWidth: size, minHeight: size),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(10),
        border: t.outline,
      ),
      child: Text(
        label,
        maxLines: 1,
        style: context.arcadeText.headlineMedium!.tabular,
      ),
    );
  }
}

class _LicenseMini extends StatelessWidget {
  const _LicenseMini(this.m);

  final Json m;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final progress = (_int(m['xp_pct']) / 100).clamp(0.0, 1.0);

    return _MiniFrame(
      color: t.dailyDrop,
      child: Row(
        children: [
          _Badge(_str(m['rank'], '?'), size: 52),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'GUILD LICENSE · ${_str(m['rank_label'], 'Adventurer')}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall!.copyWith(letterSpacing: 1),
                ),
                Text(
                  _str(m['archetype'], 'Guild Member'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: t.pillRadius,
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    color: t.ink,
                    backgroundColor: t.surface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Lv ${_int(m['level'])} · 🔥 ${_int(m['streak'])} · '
                  '${_int(m['stamps'])}/${_int(m['stamp_total'])} stamps',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall!.tabular,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RedFlagMini extends StatelessWidget {
  const _RedFlagMini(this.m);

  final Json m;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final charges = [
      for (final c in (m['charges'] as List? ?? const []))
        if (c is Map) '${c['label']} +${_int(c['weight'])}%',
    ];

    return _MiniFrame(
      color: t.surface,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: t.redFlag,
              borderRadius: BorderRadius.circular(10),
              border: t.outline,
            ),
            child: Column(
              children: [
                const Icon(Icons.flag, size: 18),
                Text('${_int(m['score'])}%', style: text.titleLarge!.tabular),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'RED FLAG RECEIPT',
                  style: text.labelSmall!.copyWith(letterSpacing: 1),
                ),
                Text(
                  _str(m['verdict'], 'Scanned'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                if (charges.isNotEmpty)
                  Text(
                    charges.take(2).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GameResultMini extends StatelessWidget {
  const _GameResultMini(this.m);

  final Json m;

  @override
  Widget build(BuildContext context) {
    final t = context.arcade;
    final text = context.arcadeText;
    final detail = _str(m['detail']);

    return _MiniFrame(
      color: t.posterSnipe,
      child: Row(
        children: [
          const Icon(Icons.sports_esports_rounded, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _str(m['game'], 'Game').toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelSmall!.copyWith(letterSpacing: 1),
                ),
                Text(
                  _str(m['headline'], 'Result'),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                if (detail.isNotEmpty)
                  Text(
                    detail,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
