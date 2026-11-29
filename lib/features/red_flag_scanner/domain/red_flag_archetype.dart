import 'package:flutter/foundation.dart';

import 'scan_result.dart';

/// The scan endpoint returns scores and flags only, so the verdict copy lives
/// here. [id] is what gets stored; the passport prints it title-cased.
@immutable
class RedFlagArchetype {
  const RedFlagArchetype({
    required this.id,
    required this.title,
    required this.roast,
  });

  final String id;
  final String title;
  final String roast;

  static const RedFlagArchetype greenFlag = RedFlagArchetype(
    id: 'suspiciously-wholesome',
    title: 'Suspiciously Wholesome',
    roast:
        'Five picks and not one alarm. Either you are healed or you are '
        'lying to a scanner.',
  );

  /// Keyed by the backend's tag names.
  static const Map<String, RedFlagArchetype> byTag = {
    'yandere': RedFlagArchetype(
      id: 'yandere-magnet',
      title: 'Yandere Magnet',
      roast:
          'You see a locked basement and call it commitment. Please tell a '
          'friend where you are.',
    ),
    'manipulative': RedFlagArchetype(
      id: 'willing-chess-piece',
      title: 'Willing Chess Piece',
      roast:
          'They have a nine-step plan and you are step four. You think that '
          'makes you special.',
    ),
    'violent': RedFlagArchetype(
      id: 'body-count-apologist',
      title: 'Body Count Apologist',
      roast:
          '"But they had a sad backstory." So did everyone they went through.',
    ),
    'stalker': RedFlagArchetype(
      id: 'open-curtain-romantic',
      title: 'Open Curtain Romantic',
      roast:
          'Someone memorising your schedule is not devotion. Close the blinds.',
    ),
    'obsessive': RedFlagArchetype(
      id: 'intensity-addict',
      title: 'Intensity Addict',
      roast:
          'If they are not unwell about you, you are not interested. That is '
          'the whole problem.',
    ),
    'pathological_liar': RedFlagArchetype(
      id: 'plot-twist-believer',
      title: 'Plot Twist Believer',
      roast:
          'They lied in episode two, five and nine. You are sure episode ten '
          'is different.',
    ),
    'sadistic': RedFlagArchetype(
      id: 'villain-smirk-victim',
      title: 'Villain Smirk Victim',
      roast:
          'One cruel little smile and your standards left the building. They '
          'are not coming back.',
    ),
    'betrayer': RedFlagArchetype(
      id: 'backstab-collector',
      title: 'Backstab Collector',
      roast:
          'You trust the one with the closed-eye grin every single season. '
          'Every. Single. One.',
    ),
    'jealous': RedFlagArchetype(
      id: 'drama-subscriber',
      title: 'Drama Subscriber',
      roast:
          'You want them to glare at the barista for you. Seek calmer hobbies.',
    ),
    'reckless': RedFlagArchetype(
      id: 'no-plan-devotee',
      title: 'No Plan Devotee',
      roast:
          'Charging in screaming is not a personality. You would still follow '
          'them off the cliff.',
    ),
  };

  /// The tag carrying the most weight across the picks; ties go alphabetically.
  static RedFlagArchetype of(ScanResult result) {
    final totals = <String, int>{};
    for (final scanned in result.results) {
      for (final flag in scanned.flags.entries) {
        if (!byTag.containsKey(flag.key)) continue;
        totals[flag.key] = (totals[flag.key] ?? 0) + flag.value;
      }
    }
    if (totals.isEmpty) return greenFlag;
    final top = totals.keys.toList()
      ..sort((a, b) {
        final byWeight = totals[b]!.compareTo(totals[a]!);
        return byWeight != 0 ? byWeight : a.compareTo(b);
      });
    return byTag[top.first]!;
  }
}
