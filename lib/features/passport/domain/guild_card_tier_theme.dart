import 'package:flutter/material.dart';
import 'package:tilt_shine_card/tilt_shine_card.dart';

import 'guild_profile.dart';

/// Parallax offsets (logical px at full tilt) for the four depth planes of
/// the license front. Negative sits behind the card surface.
class ParallaxDepths {
  const ParallaxDepths({
    required this.back,
    required this.mid,
    required this.hero,
    required this.front,
  });

  /// Layer 0: tier foil, watermark and mascot aura.
  final double back;

  /// Layer 1: card body, ID strip and stat containers.
  final double mid;

  /// Layer 2: the mascot and the rank seal.
  final double hero;

  /// Layer 3: level badge, sparkles and the crown.
  final double front;

  /// Over-scale for the backplane so its edges stay hidden as it shifts.
  double get backScale => 1 + back.abs() / 140 + 0.01;
}

/// Pure level -> card finish mapper (matches the backend rank tiers).
/// Faces stay light-toned so ink text is legible on every finish.
class GuildCardTierTheme {
  const GuildCardTierTheme._({
    required this.rank,
    required this.finishName,
    required this.minLevel,
    required this.maxAngle,
    required this.depths,
    required this.shine,
    required this.faceColors,
    required this.borderColor,
    this.rimGlow,
    this.doubleBorder = false,
    this.crown = false,
  });

  final GuildRank rank;
  final String finishName;
  final int minLevel;

  /// Tilt in degrees at the card edge.
  final double maxAngle;

  /// Parallax separation; grows with the rank.
  final ParallaxDepths depths;
  final ShineConfig shine;

  /// Light face tints, top-left to bottom-right.
  final List<Color> faceColors;
  final Color borderColor;
  final Color? rimGlow;
  final bool doubleBorder;
  final bool crown;

  static const List<int> _mins = [1, 5, 10, 17, 25, 35, 50];

  static GuildRank rankForLevel(int level) {
    var i = 0;
    for (var k = 0; k < _mins.length; k++) {
      if (level >= _mins[k]) i = k;
    }
    return GuildRank.values[i];
  }

  /// A representative level inside [rank] (for the debug switcher).
  static int levelFor(GuildRank rank) => _mins[rank.index];

  static GuildCardTierTheme fromLevel(int level) =>
      _tiers[rankForLevel(level)]!;

  static GuildCardTierTheme forRank(GuildRank rank) => _tiers[rank]!;

  GuildRank? get _next {
    final i = rank.index + 1;
    return i < GuildRank.values.length ? GuildRank.values[i] : null;
  }

  /// Null at Monarch.
  String? get nextTierName => _next?.label;
  int? get nextTierMinLevel => _next == null ? null : _mins[_next!.index];
  String? get nextFinishName =>
      _next == null ? null : _tiers[_next]!.finishName;

  /// Levels left until the next finish; null at Monarch.
  int? levelsUntilNextUpgrade(int level) {
    final min = nextTierMinLevel;
    return min == null ? null : (min - level).clamp(1, min);
  }

  static final Map<GuildRank, GuildCardTierTheme> _tiers = {
    GuildRank.e: const GuildCardTierTheme._(
      rank: GuildRank.e,
      finishName: 'Matte Slate',
      minLevel: 1,
      maxAngle: 6,
      depths: ParallaxDepths(back: -3, mid: 0, hero: 3, front: 5),
      shine: ShineConfig(intensity: 0.12),
      faceColors: [Color(0xFFF1F3F6), Color(0xFFCFD6DF)],
      borderColor: Color(0xFF6B7684),
    ),
    GuildRank.d: const GuildCardTierTheme._(
      rank: GuildRank.d,
      finishName: 'Brushed Bronze',
      minLevel: 5,
      maxAngle: 10,
      depths: ParallaxDepths(back: -5, mid: 0, hero: 6, front: 9),
      shine: ShineConfig(
        type: ShineType.metallic,
        intensity: 0.3,
        colors: [Color(0xFFFFE0C2), Color(0xFFD08A4E), Color(0xFF8A4F22)],
        alwaysVisible: true,
      ),
      faceColors: [Color(0xFFFBE9D6), Color(0xFFD9A271)],
      borderColor: Color(0xFF8A4F22),
    ),
    GuildRank.c: const GuildCardTierTheme._(
      rank: GuildRank.c,
      finishName: 'Brushed Steel',
      minLevel: 10,
      maxAngle: 14,
      depths: ParallaxDepths(back: -7, mid: 1, hero: 9, front: 13),
      shine: ShineConfig.silver(intensity: 0.5),
      faceColors: [Color(0xFFF4F7FA), Color(0xFFB4C0CA)],
      borderColor: Color(0xFF546E7A),
    ),
    GuildRank.b: const GuildCardTierTheme._(
      rank: GuildRank.b,
      finishName: 'Polished Gold',
      minLevel: 17,
      maxAngle: 18,
      depths: ParallaxDepths(back: -9, mid: 1, hero: 12, front: 17),
      shine: ShineConfig.gold(intensity: 0.6),
      faceColors: [Color(0xFFFFF6D6), Color(0xFFF0C85A)],
      borderColor: Color(0xFFB8860B),
      rimGlow: Color(0xFFFFD54F),
    ),
    GuildRank.a: const GuildCardTierTheme._(
      rank: GuildRank.a,
      finishName: 'Crimson Amethyst',
      minLevel: 25,
      maxAngle: 22,
      depths: ParallaxDepths(back: -11, mid: 2, hero: 15, front: 21),
      shine: ShineConfig(
        type: ShineType.metallic,
        intensity: 0.7,
        colors: [Color(0xFFFF5C7A), Color(0xFFFFFFFF), Color(0xFF9C5BFF)],
        alwaysVisible: true,
      ),
      faceColors: [Color(0xFFFFDDE5), Color(0xFFD8C0F5)],
      borderColor: Color(0xFF8E1B4A),
      rimGlow: Color(0xFFC04BFF),
    ),
    GuildRank.s: const GuildCardTierTheme._(
      rank: GuildRank.s,
      finishName: 'Prismatic Foil',
      minLevel: 35,
      maxAngle: 26,
      depths: ParallaxDepths(back: -14, mid: 2, hero: 20, front: 28),
      shine: ShineConfig.holographic(intensity: 0.7),
      faceColors: [Color(0xFFF3ECFF), Color(0xFFD6F4FF)],
      borderColor: Color(0xFF3D5AFE),
      rimGlow: Color(0xFF00E5FF),
    ),
    GuildRank.monarch: const GuildCardTierTheme._(
      rank: GuildRank.monarch,
      finishName: 'Monarch Foil',
      minLevel: 50,
      maxAngle: 30,
      depths: ParallaxDepths(back: -17, mid: 3, hero: 24, front: 34),
      shine: ShineConfig.holographic(
        intensity: 0.85,
        colors: [
          Color(0xFFFFD54F),
          Color(0xFFFF8F00),
          Color(0xFFE040FB),
          Color(0xFF00E5FF),
        ],
      ),
      faceColors: [Color(0xFFFFF1C2), Color(0xFFE8B84A)],
      borderColor: Color(0xFF1A1405),
      rimGlow: Color(0xFFFFC400),
      doubleBorder: true,
      crown: true,
    ),
  };
}
