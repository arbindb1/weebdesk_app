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
  };

  @override
  bool operator ==(Object other) =>
      other is MascotPalette &&
      other.primary == primary &&
      other.accent == accent;

  @override
  int get hashCode => Object.hash(primary, accent);
}
