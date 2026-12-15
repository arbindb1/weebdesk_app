import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/storage/seen_questions_store.dart';
import '../domain/blitz_question.dart';
import 'blitz_mock_questions.dart';

typedef BlitzBatch = ({List<BlitzQuestion> questions, bool isOffline});

class BlitzRepository {
  BlitzRepository(
    this._dio, {
    Random? random,
    SeenQuestionsStore seen = const SeenQuestionsStore(),
  }) : _random = random ?? Random(),
       _seen = seen;

  static const int batchSize = 15;
  static const String path = '/api/v1/arcade/blitz';

  final Dio _dio;
  final Random _random;
  final SeenQuestionsStore _seen;

  /// Falls back to the local quote batch on any network or shape failure.
  Future<BlitzBatch> fetchBatch() async {
    try {
      final questions = await _seen.fetchUnseen<BlitzQuestion>(
        SeenQuestionsStore.blitz,
        (exclude) async {
          final res = await _dio.get<Object?>(
            path,
            queryParameters: {'exclude_ids': ?exclude},
          );
          return parseBlitzBatch(res.data);
        },
      );
      if (questions.isNotEmpty) {
        return (
          questions: List<BlitzQuestion>.unmodifiable(
            questions.take(batchSize),
          ),
          isOffline: false,
        );
      }
    } on DioException {
      // Offline or server error: use the mock batch below.
    }
    return (questions: buildMockBlitzBatch(_random), isOffline: true);
  }
}

final blitzRepositoryProvider = Provider<BlitzRepository>(
  (ref) => BlitzRepository(
    ref.watch(dioClientProvider),
    seen: ref.watch(seenQuestionsStoreProvider),
  ),
);
