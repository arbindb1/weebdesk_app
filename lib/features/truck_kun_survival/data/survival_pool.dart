import 'package:flutter/material.dart';

import '../domain/survival_models.dart';

/// Static content for Truck-kun Survival: 5 floors x 3 boss scenarios and
/// 32 draft cards. Fully offline.
abstract final class SurvivalPool {
  static const int floors = 5;

  /// Threat per floor, escalating.
  static const List<int> threats = [20, 40, 55, 78, 95];

  /// Base points per floor before multipliers.
  static const List<int> baseRewards = [100, 150, 250, 400, 700];

  static const List<List<SurvivalBoss>> bosses = [
    [
      SurvivalBoss(
        name: 'Goblin Swarm',
        floor: 1,
        threat: 20,
        icon: Icons.pest_control_rounded,
        taunt: 'There are SO many of them.',
      ),
      SurvivalBoss(
        name: 'Low-Rank Curse',
        floor: 1,
        threat: 20,
        icon: Icons.sentiment_very_dissatisfied_rounded,
        taunt: 'Grade 4. It still bites.',
      ),
      SurvivalBoss(
        name: 'Bandit Gang',
        floor: 1,
        threat: 20,
        icon: Icons.groups_rounded,
        taunt: 'Hand over the plot armor.',
        isHuman: true,
      ),
    ],
    [
      SurvivalBoss(
        name: 'Zombie Horde',
        floor: 2,
        threat: 40,
        icon: Icons.coronavirus_rounded,
        taunt: 'Brainsss... and side quests.',
      ),
      SurvivalBoss(
        name: 'Rogue Ninja Clan',
        floor: 2,
        threat: 40,
        icon: Icons.sports_martial_arts_rounded,
        taunt: 'You never saw us. Literally.',
        isHuman: true,
      ),
      SurvivalBoss(
        name: 'Hollow Pack',
        floor: 2,
        threat: 40,
        icon: Icons.masks_rounded,
        taunt: 'Your soul looks tasty.',
      ),
    ],
    [
      SurvivalBoss(
        name: 'Titan Breach',
        floor: 3,
        threat: 55,
        icon: Icons.fort_rounded,
        taunt: 'The wall was a suggestion.',
      ),
      SurvivalBoss(
        name: 'Phantom Troupe',
        floor: 3,
        threat: 55,
        icon: Icons.theater_comedy_rounded,
        taunt: 'Twelve legs. Zero mercy.',
        isHuman: true,
      ),
      SurvivalBoss(
        name: 'Sea King Kraken',
        floor: 3,
        threat: 55,
        icon: Icons.waves_rounded,
        taunt: 'Grand Line, grand appetite.',
      ),
    ],
    [
      SurvivalBoss(
        name: 'Moon Demon Council',
        floor: 4,
        threat: 78,
        icon: Icons.nightlight_round,
        taunt: 'Sunrise is six hours away.',
      ),
      SurvivalBoss(
        name: 'Akatsuki Raid',
        floor: 4,
        threat: 78,
        icon: Icons.cloud_rounded,
        taunt: 'Nice jinchuriki. Hand it over.',
        isHuman: true,
      ),
      SurvivalBoss(
        name: 'Disaster-Class Dragon',
        floor: 4,
        threat: 78,
        icon: Icons.local_fire_department_rounded,
        taunt: 'Hero Association is on lunch.',
      ),
    ],
    [
      SurvivalBoss(
        name: "Sukuna's Domain",
        floor: 5,
        threat: 95,
        icon: Icons.blur_circular_rounded,
        taunt: 'Domain Expansion: Your Problem.',
      ),
      SurvivalBoss(
        name: 'The Rumbling',
        floor: 5,
        threat: 95,
        icon: Icons.landscape_rounded,
        taunt: 'Ten thousand feet. One direction.',
      ),
      SurvivalBoss(
        name: 'Final Boss Truck-kun',
        floor: 5,
        threat: 95,
        icon: Icons.local_shipping_rounded,
        taunt: 'You again? Ready for the sequel?',
      ),
    ],
  ];

  /// 12 allies, 10 weapons, 10 curses/traps = 32.
  static const List<SurvivalCard> cards = [
    // ALLY
    SurvivalCard(
      id: 'aqua',
      name: 'Aqua as Your Healer',
      kind: CardKind.ally,
      power: -10,
      bonusPct: 50,
      icon: Icons.water_drop_rounded,
    ),
    SurvivalCard(
      id: 'megumin',
      name: 'Megumin (One Explosion)',
      kind: CardKind.ally,
      power: 24,
      icon: Icons.whatshot_rounded,
    ),
    SurvivalCard(
      id: 'saitama',
      name: 'Saitama (Bored)',
      kind: CardKind.ally,
      power: 38,
      icon: Icons.sentiment_neutral_rounded,
    ),
    SurvivalCard(
      id: 'kakashi',
      name: "Kakashi's Copycat",
      kind: CardKind.ally,
      power: 16,
      icon: Icons.visibility_rounded,
    ),
    SurvivalCard(
      id: 'nezuko',
      name: 'Nezuko in a Box',
      kind: CardKind.ally,
      power: 12,
      icon: Icons.inventory_2_rounded,
    ),
    SurvivalCard(
      id: 'goku',
      name: 'Goku (Holding Back)',
      kind: CardKind.ally,
      power: 26,
      icon: Icons.bolt_rounded,
    ),
    SurvivalCard(
      id: 'lee',
      name: 'Rock Lee (Weights Off)',
      kind: CardKind.ally,
      power: 14,
      icon: Icons.fitness_center_rounded,
    ),
    SurvivalCard(
      id: 'zenitsu',
      name: 'Zenitsu (Asleep)',
      kind: CardKind.ally,
      power: 20,
      icon: Icons.bedtime_rounded,
    ),
    SurvivalCard(
      id: 'chopper',
      name: 'Chopper Rumble',
      kind: CardKind.ally,
      power: 8,
      icon: Icons.medication_rounded,
    ),
    SurvivalCard(
      id: 'yamcha',
      name: 'Yamcha',
      kind: CardKind.ally,
      power: 2,
      icon: Icons.sentiment_dissatisfied_rounded,
    ),
    SurvivalCard(
      id: 'kon',
      name: 'Kon the Plushie',
      kind: CardKind.ally,
      power: 4,
      icon: Icons.toys_rounded,
    ),
    SurvivalCard(
      id: 'mob',
      name: 'Mob (100% Mode)',
      kind: CardKind.ally,
      power: 32,
      icon: Icons.psychology_rounded,
    ),

    // WEAPON
    SurvivalCard(
      id: 'odm',
      name: "Levi's ODM Gear",
      kind: CardKind.weapon,
      power: 28,
      icon: Icons.swap_calls_rounded,
    ),
    SurvivalCard(
      id: 'blindfold',
      name: "Gojo's Blindfold",
      kind: CardKind.weapon,
      power: 35,
      icon: Icons.remove_red_eye_rounded,
    ),
    SurvivalCard(
      id: 'plot_armor',
      name: "Luffy's Plot Armor",
      kind: CardKind.weapon,
      power: 30,
      icon: Icons.shield_rounded,
    ),
    SurvivalCard(
      id: 'death_note',
      name: 'Death Note',
      kind: CardKind.weapon,
      power: 40,
      nonHumanPenalty: 10,
      icon: Icons.menu_book_rounded,
    ),
    SurvivalCard(
      id: 'zangetsu',
      name: 'Zangetsu',
      kind: CardKind.weapon,
      power: 27,
      icon: Icons.hardware_rounded,
    ),
    SurvivalCard(
      id: 'gloves',
      name: "Ed's Alchemy Gloves",
      kind: CardKind.weapon,
      power: 18,
      icon: Icons.back_hand_rounded,
    ),
    SurvivalCard(
      id: 'kame_scroll',
      name: 'Kamehameha Scroll',
      kind: CardKind.weapon,
      power: 22,
      icon: Icons.flare_rounded,
    ),
    SurvivalCard(
      id: 'rasengan',
      name: 'Rasengan Manual',
      kind: CardKind.weapon,
      power: 20,
      icon: Icons.cyclone_rounded,
    ),
    SurvivalCard(
      id: 'thunder',
      name: 'Thunder Breathing Katana',
      kind: CardKind.weapon,
      power: 15,
      icon: Icons.electric_bolt_rounded,
    ),
    SurvivalCard(
      id: 'straw_hat',
      name: 'Borrowed Straw Hat',
      kind: CardKind.weapon,
      power: 6,
      icon: Icons.emoji_nature_rounded,
    ),

    // CURSE
    SurvivalCard(
      id: 'zoro_map',
      name: "Zoro's Map",
      kind: CardKind.curse,
      power: -15,
      doubleLoot: true,
      icon: Icons.map_rounded,
    ),
    SurvivalCard(
      id: 'truck_hug',
      name: "Truck-kun's Hug",
      kind: CardKind.curse,
      power: -25,
      icon: Icons.local_shipping_rounded,
    ),
    SurvivalCard(
      id: 'debt',
      name: 'Isekai Debt Contract',
      kind: CardKind.curse,
      power: -12,
      bonusPct: 40,
      icon: Icons.receipt_long_rounded,
    ),
    SurvivalCard(
      id: 'seal',
      name: "Orochimaru's Cursed Seal",
      kind: CardKind.curse,
      power: 30,
      bonusPct: -50,
      icon: Icons.coronavirus_rounded,
    ),
    SurvivalCard(
      id: 'gamble',
      name: "Yumeko's Gambling Chips",
      kind: CardKind.curse,
      power: -6,
      bonusPct: 100,
      icon: Icons.casino_rounded,
    ),
    SurvivalCard(
      id: 'filler',
      name: 'Filler Arc',
      kind: CardKind.curse,
      power: -14,
      bonusPct: 30,
      icon: Icons.hourglass_bottom_rounded,
    ),
    SurvivalCard(
      id: 'logout',
      name: 'No Log Out Button',
      kind: CardKind.curse,
      power: -22,
      icon: Icons.logout_rounded,
    ),
    SurvivalCard(
      id: 'friendship',
      name: 'Untested Friendship Power',
      kind: CardKind.curse,
      power: -8,
      bonusPct: 40,
      icon: Icons.favorite_rounded,
    ),
    SurvivalCard(
      id: 'ecchi',
      name: 'Convenient Steam Fog',
      kind: CardKind.curse,
      power: -18,
      bonusPct: 20,
      icon: Icons.cloud_queue_rounded,
    ),
    SurvivalCard(
      id: 'tsundere',
      name: 'Tsundere Ally (Hmph)',
      kind: CardKind.curse,
      power: 10,
      bonusPct: -30,
      icon: Icons.mood_bad_rounded,
    ),
  ];
}
