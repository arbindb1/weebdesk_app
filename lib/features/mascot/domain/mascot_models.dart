import 'package:flutter/foundation.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

bool _bool(Object? v) => v == true || v == 1 || v == 'true';

Map<String, dynamic> _map(Object? v) =>
    v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

/// The cosplay layers, in the order the server lists them.
enum MascotSlot {
  background,
  base,
  skin,
  outfit,
  footwear,
  hood,
  gesture,
  expression,
  eyes,
  hair,
  dye,
  face,
  headwear,
  accessory,
  aura,
  idle,
  move,
  frame;

  /// Every layer but the body can be taken off.
  bool get removable => this != MascotSlot.base;

  /// Drawn on the mascot itself, not behind or around the whole avatar.
  bool get worn => switch (this) {
    background || base || frame => false,
    skin ||
    outfit ||
    footwear ||
    hood ||
    gesture ||
    expression ||
    eyes ||
    hair ||
    dye ||
    face ||
    headwear ||
    accessory ||
    aura ||
    idle ||
    move => true,
  };

  String get label => switch (this) {
    footwear => 'Shoes',
    dye => 'Hair Colour',
    idle => 'Idle',
    move => 'Moves',
    face => 'Face',
    headwear => 'Headgear',
    accessory => 'Props',
    _ => '${name[0].toUpperCase()}${name.substring(1)}',
  };
}

enum MascotRarity {
  common,
  rare,
  epic,
  legendary;

  static MascotRarity parse(Object? v) =>
      values.asNameMap()['$v'] ?? MascotRarity.common;

  String get label => '${name[0].toUpperCase()}${name.substring(1)}';
}

/// One catalog row from `/mascot/wardrobe`.
@immutable
class MascotItem {
  const MascotItem({
    required this.slug,
    required this.name,
    required this.slot,
    this.rarity = MascotRarity.common,
    this.priceCoins = 0,
    this.unlockLevel = 1,
    this.isDefault = false,
    required this.assetKey,
    this.metadata = const {},
    this.isOwned = false,
    this.isEquipped = false,
    this.canAfford = false,
    this.meetsLevel = false,
  });

  /// Null for a row in a slot this build does not know.
  static MascotItem? tryParse(Object? raw) {
    final j = _map(raw);
    final slot = MascotSlot.values.asNameMap()['${j['slot']}'];
    final slug = '${j['slug'] ?? ''}';
    if (slot == null || slug.isEmpty) return null;
    return MascotItem(
      slug: slug,
      name: '${j['name'] ?? slug}',
      slot: slot,
      rarity: MascotRarity.parse(j['rarity']),
      priceCoins: _int(j['price_coins']),
      unlockLevel: _int(j['unlock_level']),
      isDefault: _bool(j['is_default']),
      assetKey: '${j['asset_key'] ?? slug}',
      metadata: _map(j['metadata']),
      isOwned: _bool(j['is_owned']),
      isEquipped: _bool(j['is_equipped']),
      canAfford: _bool(j['can_afford']),
      meetsLevel: _bool(j['meets_level']),
    );
  }

  final String slug;
  final String name;
  final MascotSlot slot;
  final MascotRarity rarity;
  final int priceCoins;
  final int unlockLevel;
  final bool isDefault;
  final String assetKey;
  final Map<String, dynamic> metadata;

  /// Player flags as of the last fetch.
  final bool isOwned;
  final bool isEquipped;
  final bool canAfford;
  final bool meetsLevel;

  String get tagline => '${metadata['tagline'] ?? ''}';

  MascotItem copyWith({bool? isOwned}) => MascotItem(
    slug: slug,
    name: name,
    slot: slot,
    rarity: rarity,
    priceCoins: priceCoins,
    unlockLevel: unlockLevel,
    isDefault: isDefault,
    assetKey: assetKey,
    metadata: metadata,
    isOwned: isOwned ?? this.isOwned,
    isEquipped: isEquipped,
    canAfford: canAfford,
    meetsLevel: meetsLevel,
  );

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'name': name,
    'slot': slot.name,
    'rarity': rarity.name,
    'price_coins': priceCoins,
    'unlock_level': unlockLevel,
    'is_default': isDefault,
    'asset_key': assetKey,
    'metadata': metadata,
    'is_owned': isOwned,
    'is_equipped': isEquipped,
    'can_afford': canAfford,
    'meets_level': meetsLevel,
  };
}

/// What is worn in each slot, as asset keys (null: nothing).
@immutable
class MascotLoadout {
  const MascotLoadout(this.layers);

  /// What the server equips for a new player.
  static const MascotLoadout starter = MascotLoadout({
    MascotSlot.background: 'bg_guild_slate',
    MascotSlot.base: 'base_classic',
    MascotSlot.outfit: 'outfit_recruit_tunic',
    MascotSlot.frame: 'frame_guild_basic',
  });

  /// Reads both the compact `{slot: asset_key}` map and the rich
  /// `{slot: {slug, asset_key, ...}}` map. A missing map, or one with no base
  /// (a player the server has not dressed yet), gives [starter].
  factory MascotLoadout.fromJson(Map<String, dynamic>? json) {
    if (json == null) return starter;
    final layers = <MascotSlot, String?>{};
    for (final slot in MascotSlot.values) {
      final v = json[slot.name];
      final key = v is Map ? v['asset_key'] ?? v['slug'] : v;
      if (key is String && key.isNotEmpty) layers[slot] = key;
    }
    return layers[MascotSlot.base] == null ? starter : MascotLoadout(layers);
  }

  final Map<MascotSlot, String?> layers;

  String? operator [](MascotSlot slot) => layers[slot];

  /// The same mascot pulling a face, for results and reactions. Its own
  /// gesture is kept unless [gestureKey] is given.
  MascotLoadout feeling(String expressionKey, [String? gestureKey]) {
    final face = withSlot(MascotSlot.expression, expressionKey);
    return gestureKey == null
        ? face
        : face.withSlot(MascotSlot.gesture, gestureKey);
  }

  MascotLoadout withSlot(MascotSlot slot, String? assetKey) =>
      MascotLoadout({...layers, slot: assetKey});

  Map<String, String?> toJson() => {
    for (final slot in MascotSlot.values) slot.name: layers[slot],
  };

  @override
  bool operator ==(Object other) =>
      other is MascotLoadout &&
      MascotSlot.values.every((s) => other[s] == this[s]);

  @override
  int get hashCode =>
      Object.hashAll([for (final s in MascotSlot.values) layers[s]]);
}

/// Everything `/mascot/wardrobe` returns.
@immutable
class MascotWardrobeSnapshot {
  const MascotWardrobeSnapshot({
    required this.coins,
    required this.level,
    required this.loadout,
    required this.catalog,
  });

  factory MascotWardrobeSnapshot.fromJson(Map<String, dynamic> j) {
    final rows = j['catalog'];
    return MascotWardrobeSnapshot(
      coins: _int(j['coins']),
      level: _int(j['level']),
      loadout: MascotLoadout.fromJson(
        j['loadout'] is Map ? _map(j['loadout']) : null,
      ),
      catalog: [
        if (rows is List)
          for (final row in rows) ?MascotItem.tryParse(row),
      ],
    );
  }

  final int coins;
  final int level;
  final MascotLoadout loadout;
  final List<MascotItem> catalog;

  List<MascotItem> itemsIn(MascotSlot slot) => [
    for (final item in catalog)
      if (item.slot == slot) item,
  ];

  /// Palette hints for the renderer.
  Map<String, Map<String, dynamic>> get metadataByKey => {
    for (final item in catalog) item.assetKey: item.metadata,
  };

  MascotWardrobeSnapshot copyWith({
    int? coins,
    MascotLoadout? loadout,
    List<MascotItem>? catalog,
  }) => MascotWardrobeSnapshot(
    coins: coins ?? this.coins,
    level: level,
    loadout: loadout ?? this.loadout,
    catalog: catalog ?? this.catalog,
  );

  Map<String, dynamic> toJson() => {
    'coins': coins,
    'level': level,
    'loadout': loadout.toJson(),
    'catalog': [for (final item in catalog) item.toJson()],
  };
}
