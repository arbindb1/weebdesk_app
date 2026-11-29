import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/scan_character.dart';
import '../domain/scan_result.dart';

/// Red Flag Scanner API. `X-Guest-UUID` is attached by [dioClientProvider].
class RedFlagRepository {
  RedFlagRepository(this._dio);

  static const String _base = '/api/v1/arcade/red-flag';
  static const String charactersPath = '$_base/characters';
  static const String scanPath = '$_base/scan';

  final Dio _dio;

  /// The server currently ignores `search` and returns a random handful, so
  /// callers must also filter what they get back.
  Future<List<ScanCharacter>> fetchCharacters({String search = ''}) async {
    final response = await _dio.get<Json>(
      charactersPath,
      queryParameters: {if (search.isNotEmpty) 'search': search},
    );
    return dataList(response.data).map(ScanCharacter.fromJson).toList();
  }

  Future<ScanResult> scan(List<int> characterIds) async {
    final response = await _dio.post<Json>(
      scanPath,
      data: {'character_ids': characterIds},
    );
    return ScanResult.fromJson(dataObject(response.data));
  }
}

final redFlagRepositoryProvider = Provider<RedFlagRepository>((ref) {
  return RedFlagRepository(ref.watch(dioClientProvider));
});
