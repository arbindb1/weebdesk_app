import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../../../core/storage/hive_boxes.dart';
import '../domain/mascot_models.dart';

/// What an unlock changed: the new balance and what is now worn.
typedef MascotUnlock = ({int coins, MascotLoadout loadout});

class MascotRepository {
  const MascotRepository(this._dio);

  final Dio _dio;

  static const String wardrobePath = '/api/v1/mascot/wardrobe';
  static const String unlockPath = '/api/v1/mascot/unlock';
  static const String loadoutPath = '/api/v1/mascot/loadout';
  static const String _cacheKey = 'mascot_wardrobe_cache';
  static const String _looksKey = 'mascot_saved_looks';

  Future<MascotWardrobeSnapshot> fetchWardrobe() async {
    final response = await _dio.get<Object?>(wardrobePath);
    return MascotWardrobeSnapshot.fromJson(dataObject(response.data));
  }

  Future<MascotUnlock> unlockItem({
    required String itemSlug,
    bool equip = true,
  }) async {
    final response = await _dio.post<Object?>(
      unlockPath,
      data: {'item_slug': itemSlug, 'equip': equip},
    );
    final data = dataObject(response.data);
    return (coins: (data['coins'] as num).toInt(), loadout: _loadout(data));
  }

  /// [loadout] maps slot name to item slug; null takes that layer off. Slots
  /// left out are not touched.
  Future<MascotLoadout> updateLoadout(Map<String, String?> loadout) async {
    final response = await _dio.put<Object?>(
      loadoutPath,
      data: {'loadout': loadout},
    );
    return _loadout(dataObject(response.data));
  }

  MascotLoadout _loadout(Json data) =>
      MascotLoadout.fromJson(Map<String, dynamic>.from(data['loadout'] as Map));

  /// Looks saved on this device, newest last.
  List<MascotLoadout> readLooks() {
    try {
      final raw = Hive.box<String>(HiveBoxes.identity).get(_looksKey);
      if (raw == null) return const [];
      return [
        for (final look in jsonDecode(raw) as List)
          MascotLoadout.fromJson(Map<String, dynamic>.from(look as Map)),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeLooks(List<MascotLoadout> looks) => Hive.box<String>(
    HiveBoxes.identity,
  ).put(_looksKey, jsonEncode([for (final look in looks) look.toJson()]));

  /// Last server snapshot, so the studio opens instantly and offline.
  MascotWardrobeSnapshot? readCache() {
    try {
      final raw = Hive.box<String>(HiveBoxes.identity).get(_cacheKey);
      if (raw == null) return null;
      return MascotWardrobeSnapshot.fromJson(jsonDecode(raw) as Json);
    } catch (_) {
      return null;
    }
  }

  Future<void> writeCache(MascotWardrobeSnapshot s) async {
    try {
      await Hive.box<String>(
        HiveBoxes.identity,
      ).put(_cacheKey, jsonEncode(s.toJson()));
    } catch (_) {
      // A cache miss must never break the studio.
    }
  }
}

final mascotRepositoryProvider = Provider<MascotRepository>(
  (ref) => MascotRepository(ref.watch(dioClientProvider)),
);
