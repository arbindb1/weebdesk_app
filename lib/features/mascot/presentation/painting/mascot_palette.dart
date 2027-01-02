import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

/// Two tones for one layer. Art colors live here, not in the widgets.
@immutable
class MascotPalette {
  const MascotPalette(this.primary, this.accent);

  /// Server `primary_hex` / `accent_hex` first, then the built-in catalog
  /// colors, then a color derived from [assetKey] so anything new still draws.
  factory MascotPalette.resolve(
    String assetKey,
    Map<String, dynamic>? metadata,
  ) {
    final fallback = _catalog[assetKey] ?? _derived(assetKey);
    return MascotPalette(
      _hex(metadata?['primary_hex']) ?? fallback.primary,
      _hex(metadata?['accent_hex']) ?? fallback.accent,
    );
  }

  final Color primary;
  final Color accent;

  static Color? _hex(Object? v) {
    final s = '${v ?? ''}'.replaceFirst('#', '');
    if (s.length != 6) return null;
    final rgb = int.tryParse(s, radix: 16);
    return rgb == null ? null : Color(0xFF000000 | rgb);
  }

  /// Stable across runs, unlike `String.hashCode`.
  static MascotPalette _derived(String key) {
    var seed = 0;
    for (final unit in key.codeUnits) {
      seed = (seed * 31 + unit) % 360;
    }
    return MascotPalette(
      HSLColor.fromAHSL(1, seed.toDouble(), 0.6, 0.68).toColor(),
      HSLColor.fromAHSL(1, (seed + 40) % 360, 0.55, 0.38).toColor(),
    );
  }

  /// Mirrors the backend `MascotItemSeeder`.
  static const Map<String, MascotPalette> _catalog = {
    'bg_guild_slate': MascotPalette(Color(0xFF334155), Color(0xFF94A3B8)),
    'bg_sakura_drift': MascotPalette(Color(0xFFFBCFE8), Color(0xFFDB2777)),
    'bg_neon_district': MascotPalette(Color(0xFF1E1B4B), Color(0xFF22D3EE)),
    'bg_starfall_shrine': MascotPalette(Color(0xFF312E81), Color(0xFFFDE68A)),
    'bg_monarch_aura': MascotPalette(Color(0xFF1A0B2E), Color(0xFFA855F7)),
    'base_classic': MascotPalette(Color(0xFFFDE7D3), Color(0xFFF59E9E)),
    'base_matcha': MascotPalette(Color(0xFFD9F99D), Color(0xFF4D7C0F)),
    'base_midnight_neko': MascotPalette(Color(0xFF374151), Color(0xFFFACC15)),
    'base_frost_kit': MascotPalette(Color(0xFFE0F2FE), Color(0xFF0284C7)),
    'base_ember_spirit': MascotPalette(Color(0xFFFDBA74), Color(0xFFDC2626)),
    'outfit_recruit_tunic': MascotPalette(Color(0xFFA8A29E), Color(0xFF57534E)),
    'outfit_academy_blazer': MascotPalette(
      Color(0xFF1E3A8A),
      Color(0xFFF8FAFC),
    ),
    'outfit_flame_haori': MascotPalette(Color(0xFFF97316), Color(0xFF111827)),
    'outfit_star_idol': MascotPalette(Color(0xFFF472B6), Color(0xFFFDE047)),
    'outfit_vanguard_coat': MascotPalette(Color(0xFF7F1D1D), Color(0xFFFBBF24)),
    'head_ribbon_band': MascotPalette(Color(0xFFEF4444), Color(0xFFFFFFFF)),
    'head_straw_wanderer': MascotPalette(Color(0xFFD6A756), Color(0xFF7C2D12)),
    'head_kitsune_mask': MascotPalette(Color(0xFFF8FAFC), Color(0xFFEF4444)),
    'head_mage_hat': MascotPalette(Color(0xFF4C1D95), Color(0xFFFCD34D)),
    'head_sovereign_crown': MascotPalette(Color(0xFFF59E0B), Color(0xFF7C3AED)),
    'acc_bento_box': MascotPalette(Color(0xFFB91C1C), Color(0xFFFDE68A)),
    'acc_paper_fan': MascotPalette(Color(0xFFF1F5F9), Color(0xFF2563EB)),
    'acc_glow_sticks': MascotPalette(Color(0xFF22C55E), Color(0xFFEC4899)),
    'acc_familiar_orb': MascotPalette(Color(0xFF67E8F9), Color(0xFF6366F1)),
    'acc_spirit_blade': MascotPalette(Color(0xFFC7D2FE), Color(0xFF4F46E5)),
    'frame_guild_basic': MascotPalette(Color(0xFF1E1B4B), Color(0xFFC7D2FE)),
    'frame_sakura_ring': MascotPalette(Color(0xFFF9A8D4), Color(0xFFBE185D)),
    'frame_manga_panel': MascotPalette(Color(0xFF111827), Color(0xFFF9FAFB)),
    'frame_obsidian_flame': MascotPalette(Color(0xFF0B0B10), Color(0xFFF43F5E)),
    'outfit_red_scarf': MascotPalette(Color(0xFFDC2626), Color(0xFF7F1D1D)),
    'outfit_mesh_scarf': MascotPalette(Color(0xFF3F4A5A), Color(0xFF9CA3AF)),
    'outfit_sakura_kimono': MascotPalette(Color(0xFFF9A8D4), Color(0xFF9D174D)),
    'outfit_shadow_cloak': MascotPalette(Color(0xFF1F2937), Color(0xFFDC2626)),
    'outfit_battle_collar': MascotPalette(Color(0xFF4338CA), Color(0xFFFBBF24)),
    'outfit_royal_cape': MascotPalette(Color(0xFFB91C1C), Color(0xFFFBBF24)),
    'face_round_glasses': MascotPalette(Color(0xFF3B2F63), Color(0xFFBAE6FD)),
    'face_sparkle_blush': MascotPalette(Color(0xFFFB7185), Color(0xFFBE123C)),
    'face_hero_scar': MascotPalette(Color(0xFFF87171), Color(0xFF7F1D1D)),
    'face_scouter': MascotPalette(Color(0xFF4ADE80), Color(0xFF64748B)),
    'face_rune_mark': MascotPalette(Color(0xFF22D3EE), Color(0xFFF8FAFC)),
    'face_battle_eyes': MascotPalette(Color(0xFFF43F5E), Color(0xFFFB923C)),
    'head_shinobi_band': MascotPalette(Color(0xFF1E3A8A), Color(0xFFCBD5E1)),
    'head_oni_horns': MascotPalette(Color(0xFFEF4444), Color(0xFFFDE68A)),
    'head_blaze_hair': MascotPalette(Color(0xFFFACC15), Color(0xFFF97316)),
    'head_kabuto_crest': MascotPalette(Color(0xFF7F1D1D), Color(0xFFFBBF24)),
    'head_spirit_halo': MascotPalette(Color(0xFFFDE68A), Color(0xFFFFFFFF)),
    'acc_scroll': MascotPalette(Color(0xFFFDE68A), Color(0xFFDC2626)),
    'acc_ramen_bowl': MascotPalette(Color(0xFFDC2626), Color(0xFFFBBF24)),
    'acc_boba_cup': MascotPalette(Color(0xFFBEF264), Color(0xFFDB2777)),
    'acc_talismans': MascotPalette(Color(0xFFFEF3C7), Color(0xFFDC2626)),
    'acc_katana_hilt': MascotPalette(Color(0xFF334155), Color(0xFFB91C1C)),
    'aura_sakura_drift': MascotPalette(Color(0xFFF9A8D4), Color(0xFFBE185D)),
    'aura_spirit_flames': MascotPalette(Color(0xFF60A5FA), Color(0xFFE0F2FE)),
    'aura_shadow_mist': MascotPalette(Color(0xFF4C1D95), Color(0xFFA78BFA)),
    'aura_lightning': MascotPalette(Color(0xFFFDE047), Color(0xFF38BDF8)),
    'aura_kanji_orbs': MascotPalette(Color(0xFFC4B5FD), Color(0xFF3B0764)),
    'aura_golden_power': MascotPalette(Color(0xFFFBBF24), Color(0xFFFEF08A)),
  };

  @override
  bool operator ==(Object other) =>
      other is MascotPalette &&
      other.primary == primary &&
      other.accent == accent;

  @override
  int get hashCode => Object.hash(primary, accent);
}
