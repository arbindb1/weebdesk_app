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
    final fallback =
        _catalog[assetKey] ??
        (assetKey == kOwnHair ? _ownHair : _derived(assetKey));
    return MascotPalette(
      _hex(metadata?['primary_hex']) ?? fallback.primary,
      _hex(metadata?['accent_hex']) ?? fallback.accent,
    );
  }

  /// The mascot's own hair, seen when the hood is off and no style is worn.
  static const String kOwnHair = 'hair_koma_own';
  static const _ownHair = MascotPalette(Color(0xFFF9A184), Color(0xFFFFD9C7));

  final Color primary;
  final Color accent;

  /// Every asset key with built-in art.
  static Iterable<String> get catalogKeys => _catalog.keys;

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
    'bg_classroom_sunset': MascotPalette(Color(0xFFFDBA74), Color(0xFFF472B6)),
    'bg_summer_sky': MascotPalette(Color(0xFF38BDF8), Color(0xFFFFFFFF)),
    'bg_manga_burst': MascotPalette(Color(0xFFFFFFFF), Color(0xFF1E1B4B)),
    'bg_torii_dusk': MascotPalette(Color(0xFFDC2626), Color(0xFF7C3AED)),
    'bg_lantern_festival': MascotPalette(Color(0xFF1E1B4B), Color(0xFFFBBF24)),
    'bg_moonlit_bamboo': MascotPalette(Color(0xFF0F3D3E), Color(0xFF4ADE80)),
    'base_sakura_mochi': MascotPalette(Color(0xFFFBCFE8), Color(0xFFEC4899)),
    'base_galaxy_drop': MascotPalette(Color(0xFF818CF8), Color(0xFF22D3EE)),
    'base_golden_mochi': MascotPalette(Color(0xFFFDE047), Color(0xFFF59E0B)),
    'outfit_arcade_track': MascotPalette(Color(0xFF0EA5E9), Color(0xFFF43F5E)),
    'outfit_gakuran': MascotPalette(Color(0xFF272B3F), Color(0xFFFBBF24)),
    'outfit_sailor_uniform': MascotPalette(
      Color(0xFF1E3A8A),
      Color(0xFFEF4444),
    ),
    'outfit_cafe_apron': MascotPalette(Color(0xFF3F3354), Color(0xFFF9A8D4)),
    'outfit_wave_happi': MascotPalette(Color(0xFF1D4ED8), Color(0xFFBFDBFE)),
    'outfit_dojo_gi': MascotPalette(Color(0xFFF97316), Color(0xFF1D4ED8)),
    'outfit_shinobi_vest': MascotPalette(Color(0xFF4D7C4A), Color(0xFFA3B18A)),
    'outfit_neko_onesie': MascotPalette(Color(0xFFFBBF6B), Color(0xFFFDE047)),
    'outfit_checker_haori': MascotPalette(Color(0xFF7C3AED), Color(0xFF2E1065)),
    'outfit_sea_rover': MascotPalette(Color(0xFFDC2626), Color(0xFFFACC15)),
    'outfit_star_mage': MascotPalette(Color(0xFF312E81), Color(0xFFFDE68A)),
    'outfit_spirit_robe': MascotPalette(Color(0xFF1F2233), Color(0xFFA5B4FC)),
    'outfit_storm_coat': MascotPalette(Color(0xFF1E2A4A), Color(0xFF38BDF8)),
    'outfit_dragon_onesie': MascotPalette(Color(0xFF34D399), Color(0xFFFBBF24)),
    'outfit_mecha_suit': MascotPalette(Color(0xFFF8FAFC), Color(0xFFE11D48)),
    'outfit_star_knight': MascotPalette(Color(0xFF94A3B8), Color(0xFFFBBF24)),
    'expr_joy': MascotPalette(Color(0xFFF59E0B), Color(0xFFFDE68A)),
    'expr_wink': MascotPalette(Color(0xFFF472B6), Color(0xFFFDE047)),
    'expr_determined': MascotPalette(Color(0xFFF97316), Color(0xFFFDE047)),
    'expr_tears': MascotPalette(Color(0xFF38BDF8), Color(0xFFBAE6FD)),
    'expr_sleepy': MascotPalette(Color(0xFF6366F1), Color(0xFFC7D2FE)),
    'expr_deadpan': MascotPalette(Color(0xFF64748B), Color(0xFFCBD5E1)),
    'expr_shocked': MascotPalette(Color(0xFF8B5CF6), Color(0xFFDDD6FE)),
    'expr_pout': MascotPalette(Color(0xFFFB7185), Color(0xFFFECDD3)),
    'expr_shy': MascotPalette(Color(0xFFF43F5E), Color(0xFFFECDD3)),
    'expr_angry': MascotPalette(Color(0xFFDC2626), Color(0xFFFCA5A5)),
    'expr_squee': MascotPalette(Color(0xFFEC4899), Color(0xFFFBCFE8)),
    'expr_smug': MascotPalette(Color(0xFF14B8A6), Color(0xFF99F6E4)),
    'expr_dizzy': MascotPalette(Color(0xFFA855F7), Color(0xFFE9D5FF)),
    'expr_heart_eyes': MascotPalette(Color(0xFFF43F5E), Color(0xFFFDA4AF)),
    'expr_starry': MascotPalette(Color(0xFFFACC15), Color(0xFFFEF9C3)),
    'expr_villain': MascotPalette(Color(0xFF7C3AED), Color(0xFFF43F5E)),
    'eyes_ruby': MascotPalette(Color(0xFFDC2626), Color(0xFFFCA5A5)),
    'eyes_amber': MascotPalette(Color(0xFFD97706), Color(0xFFFDE68A)),
    'eyes_sapphire': MascotPalette(Color(0xFF2563EB), Color(0xFFBFDBFE)),
    'eyes_emerald': MascotPalette(Color(0xFF059669), Color(0xFFA7F3D0)),
    'eyes_violet': MascotPalette(Color(0xFF7C3AED), Color(0xFFDDD6FE)),
    'eyes_dragon_slit': MascotPalette(Color(0xFFCA8A04), Color(0xFFFEF08A)),
    'eyes_odd': MascotPalette(Color(0xFFDC2626), Color(0xFF2563EB)),
    'eyes_star_pupil': MascotPalette(Color(0xFFDB2777), Color(0xFFFEF08A)),
    'eyes_love': MascotPalette(Color(0xFFF472B6), Color(0xFFFFF1F2)),
    'eyes_ripple': MascotPalette(Color(0xFFA78BFA), Color(0xFF4C1D95)),
    'hair_hero_spikes': MascotPalette(Color(0xFF2B2B40), Color(0xFF8B8BB0)),
    'hair_soft_bob': MascotPalette(Color(0xFFF9A8D4), Color(0xFFFDE2F0)),
    'hair_ahoge_fluff': MascotPalette(Color(0xFF9A6240), Color(0xFFE7BE97)),
    'hair_curtain_part': MascotPalette(Color(0xFFD6A35C), Color(0xFFFBE7B8)),
    'hair_hime_cut': MascotPalette(Color(0xFF312A4F), Color(0xFF9D8FD1)),
    'hair_cloud_curls': MascotPalette(Color(0xFFC4B5FD), Color(0xFFF3EEFF)),
    'hair_twin_tails': MascotPalette(Color(0xFF2DD4BF), Color(0xFFF472B6)),
    'hair_ocean_braids': MascotPalette(Color(0xFF3B82F6), Color(0xFFBFDBFE)),
    'hair_silver_sweep': MascotPalette(Color(0xFFDCE1EE), Color(0xFFFFFFFF)),
    'hair_flame_crest': MascotPalette(Color(0xFFEF4444), Color(0xFFFDBA74)),
    'hair_split_dye': MascotPalette(Color(0xFFF8FAFC), Color(0xFFE11D48)),
    'hair_golden_upsweep': MascotPalette(Color(0xFFFACC15), Color(0xFFFFFBEB)),
    'face_nose_bandage': MascotPalette(Color(0xFFFDE68A), Color(0xFFF8B4A0)),
    'face_fox_whiskers': MascotPalette(Color(0xFF7C2D12), Color(0xFFF472B6)),
    'face_moon_mark': MascotPalette(Color(0xFF7C3AED), Color(0xFFFDE047)),
    'face_cloth_mask': MascotPalette(Color(0xFF334155), Color(0xFF64748B)),
    'face_cool_shades': MascotPalette(Color(0xFF1F2937), Color(0xFF94A3B8)),
    'face_eyepatch': MascotPalette(Color(0xFF1E1B4B), Color(0xFFF43F5E)),
    'face_monocle': MascotPalette(Color(0xFFFBBF24), Color(0xFFE0F2FE)),
    'head_lucky_leaf': MascotPalette(Color(0xFF84CC16), Color(0xFF3F6212)),
    'head_artist_beret': MascotPalette(Color(0xFFDC2626), Color(0xFFFCA5A5)),
    'head_flower_crown': MascotPalette(Color(0xFFFBCFE8), Color(0xFFFBBF24)),
    'head_frill_band': MascotPalette(Color(0xFFFFFFFF), Color(0xFFF472B6)),
    'head_headphones': MascotPalette(Color(0xFFF43F5E), Color(0xFFFDE047)),
    'head_pilot_goggles': MascotPalette(Color(0xFF92602E), Color(0xFF7DD3FC)),
    'head_mochi_slime': MascotPalette(Color(0xFF60A5FA), Color(0xFFF9A8D4)),
    'head_moon_tiara': MascotPalette(Color(0xFFFBBF24), Color(0xFFEC4899)),
    'head_tiny_tophat': MascotPalette(Color(0xFF1E1B4B), Color(0xFFF43F5E)),
    'head_dragon_horns': MascotPalette(Color(0xFF6D28D9), Color(0xFFFBBF24)),
    'acc_onigiri': MascotPalette(Color(0xFFFFFFFF), Color(0xFF1F2937)),
    'acc_taiyaki': MascotPalette(Color(0xFFE2A04A), Color(0xFF9A5B1E)),
    'acc_manga_volume': MascotPalette(Color(0xFF8B5CF6), Color(0xFFFDE047)),
    'acc_idol_mic': MascotPalette(Color(0xFFF9A8D4), Color(0xFF7C3AED)),
    'acc_wagasa': MascotPalette(Color(0xFFDC2626), Color(0xFFFEF3C7)),
    'acc_star_wand': MascotPalette(Color(0xFFFDE047), Color(0xFFF472B6)),
    'acc_fox_tails': MascotPalette(Color(0xFFFB923C), Color(0xFFFFF7ED)),
    'acc_demon_wings': MascotPalette(Color(0xFF4C1D95), Color(0xFFF472B6)),
    'acc_angel_wings': MascotPalette(Color(0xFFFFFFFF), Color(0xFFBAE6FD)),
    'aura_fireflies': MascotPalette(Color(0xFFBEF264), Color(0xFFFEF9C3)),
    'aura_heartbeat': MascotPalette(Color(0xFFFB7185), Color(0xFFFBCFE8)),
    'aura_snowfall': MascotPalette(Color(0xFFFFFFFF), Color(0xFF60A5FA)),
    'aura_speed_lines': MascotPalette(Color(0xFF1E1B4B), Color(0xFFF43F5E)),
    'aura_dragon_fire': MascotPalette(Color(0xFFEF4444), Color(0xFFFDE047)),
    'frame_bamboo': MascotPalette(Color(0xFF84CC16), Color(0xFF365314)),
    'frame_pixel_quest': MascotPalette(Color(0xFF312E81), Color(0xFF34D399)),
    'frame_wave_crest': MascotPalette(Color(0xFF1D4ED8), Color(0xFFDBEAFE)),
    'frame_starry_gold': MascotPalette(Color(0xFF312E81), Color(0xFFFBBF24)),
    'hood_off': MascotPalette(Color(0xFFFF9F82), Color(0xFFE0705F)),
    'hood_plain': MascotPalette(Color(0xFFFF9F82), Color(0xFFFFC9B5)),
    'hood_bear': MascotPalette(Color(0xFFFF9F82), Color(0xFFFFE0D3)),
    'hood_cat': MascotPalette(Color(0xFFFF9F82), Color(0xFFFFD0DC)),
    'hood_bunny': MascotPalette(Color(0xFFFF9F82), Color(0xFFFFD0DC)),
    'hood_fox': MascotPalette(Color(0xFFFF9F82), Color(0xFFFFF1E8)),
    'hood_frog': MascotPalette(Color(0xFFFF9F82), Color(0xFFFFF1E8)),
    'outfit_straw_captain': MascotPalette(Color(0xFFDC2626), Color(0xFFFACC15)),
    'outfit_orange_shinobi': MascotPalette(
      Color(0xFFF97316),
      Color(0xFF1F2937),
    ),
    'outfit_hemp_kimono': MascotPalette(Color(0xFFF9A8D4), Color(0xFFDB2777)),
    'outfit_hero_jumpsuit': MascotPalette(Color(0xFF15803D), Color(0xFFDC2626)),
    'outfit_sorcerer_uniform': MascotPalette(
      Color(0xFF27294A),
      Color(0xFFFBBF24),
    ),
    'outfit_breath_checker': MascotPalette(
      Color(0xFF16A085),
      Color(0xFF134E4A),
    ),
    'outfit_thunder_haori': MascotPalette(Color(0xFFFACC15), Color(0xFFFFFFFF)),
    'outfit_moon_guardian': MascotPalette(Color(0xFFFFFFFF), Color(0xFF2563EB)),
    'outfit_scout_harness': MascotPalette(Color(0xFFB08250), Color(0xFF6B4423)),
    'outfit_crimson_cloud': MascotPalette(Color(0xFF1F2030), Color(0xFFDC2626)),
    'outfit_soul_captain': MascotPalette(Color(0xFFF8FAFC), Color(0xFF1F2233)),
    'outfit_warrior_armor': MascotPalette(Color(0xFFF8FAFC), Color(0xFFEAB308)),
    'eyes_copy_wheel': MascotPalette(Color(0xFFDC2626), Color(0xFFFCA5A5)),
    'eyes_endless_sky': MascotPalette(Color(0xFF38BDF8), Color(0xFFE0F2FE)),
    'eyes_all_seeing': MascotPalette(Color(0xFFE0E7FF), Color(0xFFA5B4FC)),
    'hair_straw_captain': MascotPalette(Color(0xFF26262F), Color(0xFF77778C)),
    'hair_moss_swordsman': MascotPalette(Color(0xFF4D9A5B), Color(0xFFA7D9A8)),
    'hair_vessel_undercut': MascotPalette(Color(0xFFF48FA9), Color(0xFF5B3340)),
    'hair_green_hero': MascotPalette(Color(0xFF1E6B45), Color(0xFF4ADE80)),
    'hair_captain_undercut': MascotPalette(
      Color(0xFF272733),
      Color(0xFF3A3A48),
    ),
    'hair_thunder_bob': MascotPalette(Color(0xFFFDE047), Color(0xFFF97316)),
    'hair_blast_spikes': MascotPalette(Color(0xFFEBD9A0), Color(0xFFFFF7DB)),
    'hair_water_slayer': MascotPalette(Color(0xFF6B2434), Color(0xFFB5453F)),
    'hair_sunburst': MascotPalette(Color(0xFFFBC531), Color(0xFFFFF3B0)),
    'hair_soul_substitute': MascotPalette(Color(0xFFF58A2A), Color(0xFFFFD0A0)),
    'hair_bamboo_sister': MascotPalette(Color(0xFF2B1B22), Color(0xFFF97316)),
    'hair_lone_avenger': MascotPalette(Color(0xFF23263F), Color(0xFF6B74A8)),
    'hair_moon_buns': MascotPalette(Color(0xFFFCD34D), Color(0xFFFFF7CC)),
    'hair_warrior_palm': MascotPalette(Color(0xFF1F1F2B), Color(0xFF6E6E88)),
    'hair_copy_ninja': MascotPalette(Color(0xFFCBD5E1), Color(0xFFF8FAFC)),
    'hair_limitless_white': MascotPalette(Color(0xFFF1F5F9), Color(0xFFFFFFFF)),
    'hair_wild_hunter': MascotPalette(Color(0xFF20242C), Color(0xFF4ADE80)),
    'face_stitch_scar': MascotPalette(Color(0xFF7F3B34), Color(0xFFFFE1CC)),
    'face_eye_slash': MascotPalette(Color(0xFF9F1239), Color(0xFFFDA4AF)),
    'face_ember_mark': MascotPalette(Color(0xFF991B1B), Color(0xFFDC2626)),
    'face_sun_earrings': MascotPalette(Color(0xFFFFFFFF), Color(0xFFDC2626)),
    'face_bamboo_muzzle': MascotPalette(Color(0xFF84CC5A), Color(0xFFB91C1C)),
    'face_blindfold': MascotPalette(Color(0xFF1F2030), Color(0xFF4B4D6B)),
    'face_curse_marks': MascotPalette(Color(0xFF1F2030), Color(0xFFDC2626)),
    'face_spiral_mask': MascotPalette(Color(0xFFF28A2E), Color(0xFF7C2D12)),
    'face_hollow_mask': MascotPalette(Color(0xFFF8FAFC), Color(0xFFDC2626)),
    'head_straw_captain': MascotPalette(Color(0xFFF2C75C), Color(0xFFDC2626)),
    'head_tilted_band': MascotPalette(Color(0xFF27365C), Color(0xFFCBD5E1)),
    'head_trainer_cap': MascotPalette(Color(0xFFDC2626), Color(0xFFFFFFFF)),
    'head_surgeon_cap': MascotPalette(Color(0xFFF8FAFC), Color(0xFF3F3F4F)),
    'head_reindeer_hat': MascotPalette(Color(0xFFEC6A8C), Color(0xFF8B5A3C)),
    'head_mind_cones': MascotPalette(Color(0xFFDC2626), Color(0xFFFCA5A5)),
    'head_boar_mask': MascotPalette(Color(0xFF8A93A6), Color(0xFFF2A7A7)),
    'acc_meat_bone': MascotPalette(Color(0xFFB45333), Color(0xFFFFF7ED)),
    'acc_star_orb': MascotPalette(Color(0xFFF59E0B), Color(0xFFDC2626)),
    'acc_wind_shuriken': MascotPalette(Color(0xFF64748B), Color(0xFFCBD5E1)),
    'acc_fate_notebook': MascotPalette(Color(0xFF18181B), Color(0xFFF4F4F5)),
    'acc_bamboo_box': MascotPalette(Color(0xFFA87445), Color(0xFF5B3A1E)),
    'acc_triple_blades': MascotPalette(Color(0xFF16A34A), Color(0xFFB91C1C)),
    'acc_spiral_sphere': MascotPalette(Color(0xFF60A5FA), Color(0xFFE0F2FE)),
    'acc_giant_cleaver': MascotPalette(Color(0xFFAEB9CC), Color(0xFF4B5563)),
    'aura_black_flash': MascotPalette(Color(0xFFEF4444), Color(0xFF111018)),
    'aura_fox_cloak': MascotPalette(Color(0xFFF97316), Color(0xFFFDBA74)),
  };

  @override
  bool operator ==(Object other) =>
      other is MascotPalette &&
      other.primary == primary &&
      other.accent == accent;

  @override
  int get hashCode => Object.hash(primary, accent);
}
