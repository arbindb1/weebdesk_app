import 'dart:math';

import 'package:hive/hive.dart';

import 'hive_boxes.dart';

class GuestIdentityService {
  static const String _guestUuidKey = 'guest_uuid';

  String getOrCreateGuestUuid() {
    final box = Hive.box<String>(HiveBoxes.identity);
    final existing = box.get(_guestUuidKey);
    if (existing != null) return existing;

    final generated = _generateUuidV4();
    box.put(_guestUuidKey, generated);
    return generated;
  }

  String _generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    String hex(int start, int end) => bytes
        .sublist(start, end)
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();

    return '${hex(0, 4)}-${hex(4, 6)}-${hex(6, 8)}-${hex(8, 10)}-${hex(10, 16)}';
  }
}
