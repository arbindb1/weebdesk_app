import 'package:flutter/material.dart';

import '../domain/match_models.dart';

const Color kWinColor = Color(0xFF1E9E64);
const Color kLossColor = Color(0xFFE5303F);
const Color kDrawColor = Color(0xFFE0A21B);

Color resultColor(MatchResult r) => switch (r) {
  MatchResult.win => kWinColor,
  MatchResult.loss => kLossColor,
  MatchResult.draw => kDrawColor,
};

/// Title and icon for a `game_type`. Unknown types get a readable fallback.
({String title, IconData icon}) gameMeta(String type) => switch (type) {
  'poster_snipe' => (title: 'Poster Snipe', icon: Icons.image_search_rounded),
  'pass_the_bomb' => (
    title: 'Pass the Bomb',
    icon: Icons.local_fire_department_rounded,
  ),
  'forehead_charades' => (
    title: 'Forehead Charades',
    icon: Icons.theater_comedy_rounded,
  ),
  'weeb_feud' ||
  'family_feud' => (title: 'Weeb Feud', icon: Icons.groups_rounded),
  'would_you_rather' => (
    title: 'Would You Rather',
    icon: Icons.balance_rounded,
  ),
  'pvp_1v1' ||
  'arena_1v1' => (title: '1v1 Duel', icon: Icons.sports_mma_rounded),
  _ => (
    title: type
        .split('_')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' '),
    icon: Icons.sports_esports_rounded,
  ),
};

String modeLabel(String mode) => switch (mode) {
  'solo' => 'Solo',
  'party' => 'Party',
  'pvp_1v1' => '1v1',
  _ => mode.isEmpty ? 'Solo' : mode,
};

/// `just now`, `4m ago`, `3h ago`, `2d ago`, then a short date.
String relativeTime(DateTime? at, {DateTime? now}) {
  if (at == null) return '';
  final d = (now ?? DateTime.now()).difference(at);
  if (d.inSeconds < 60) return 'just now';
  if (d.inMinutes < 60) return '${d.inMinutes}m ago';
  if (d.inHours < 24) return '${d.inHours}h ago';
  if (d.inDays < 30) return '${d.inDays}d ago';
  return '${at.day}/${at.month}/${at.year}';
}

String signed(int v) => v > 0 ? '+$v' : '$v';

String percent(double v) =>
    '${(v <= 1 && v > 0 ? v * 100 : v).round().clamp(0, 100)}%';
