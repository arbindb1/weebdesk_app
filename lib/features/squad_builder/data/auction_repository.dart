import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/json.dart';
import '../domain/auction_models.dart';
import 'auction_bot_roster.dart';

/// `/api/v1/arcade/squad-auction/*`. The Dio client adds `X-Guest-UUID`.
class AuctionRepository {
  const AuctionRepository(this._dio);

  static const String _rooms = '/api/v1/arcade/squad-auction/rooms';

  final Dio _dio;

  Future<AuctionRoom> create(String playerName, {bool vsBot = false}) => _room(
    _dio.post(_rooms, data: {'player_name': playerName, 'vs_bot': vsBot}),
  );

  Future<AuctionRoom> join(String code, String playerName) =>
      _room(_dio.post('$_rooms/$code/join', data: {'player_name': playerName}));

  Future<AuctionRoom> fetch(String code) => _room(_dio.get('$_rooms/$code'));

  Future<AuctionRoom> bid(String code, int amount) =>
      _room(_dio.post('$_rooms/$code/bid', data: {'amount': amount}));

  Future<AuctionRoom> _room(Future<Response<Object?>> request) async {
    final response = await request;
    return _withPhotos(AuctionRoom.fromJson(dataObject(response.data)));
  }

  /// Fills missing card art from the bundled name-to-photo map.
  AuctionRoom _withPhotos(AuctionRoom room) {
    AuctionPlayer fill(AuctionPlayer p) => AuctionPlayer(
      name: p.name,
      budget: p.budget,
      hasBid: p.hasBid,
      squad: [
        for (final pick in p.squad)
          AuctionPick(
            paid: pick.paid,
            character: pick.character.withImage(
              pick.character.imageUrl ?? auctionPhotoFor(pick.character.name),
            ),
          ),
      ],
    );

    return AuctionRoom(
      code: room.code,
      status: room.status,
      you: room.you,
      isBotMatch: room.isBotMatch,
      p1: fill(room.p1),
      p2: fill(room.p2),
      lotCount: room.lotCount,
      currentLot: room.currentLot,
      resolvedLots: room.resolvedLots,
      battleResult: room.battleResult,
    );
  }
}

final auctionRepositoryProvider = Provider<AuctionRepository>(
  (ref) => AuctionRepository(ref.watch(dioClientProvider)),
);
