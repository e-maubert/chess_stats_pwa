import 'dart:convert';

import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/chess_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _game({String? blackUuid}) => {
      'url': 'https://www.chess.com/game/live/1',
      'time_class': 'blitz',
      'time_control': '180',
      'rated': true,
      'end_time': 1764000000,
      'white': {'username': 'Alice', 'rating': 1500, 'result': 'win', 'uuid': 'AAAA-alice'},
      'black': {
        'username': 'Bob',
        'rating': 1480,
        'result': 'resigned',
        if (blackUuid != null) 'uuid': blackUuid,
      },
    };

void main() {
  Future<CountryGame> parse(Map<String, dynamic> game) async {
    final client = MockClient((request) async => http.Response(jsonEncode({'games': [game]}), 200));
    const month = YearMonth(2026, 11);
    final result = await ChessApiService(client: client).fetchMonths('alice', [month]);
    return result[month]!.single;
  }

  test("identifiant chess.com de l'adversaire lu dans la partie (en minuscules)", () async {
    final game = await parse(_game(blackUuid: '0A8ECA22-9700-11E1-8014-000000000000'));
    expect(game.opponent, 'Bob');
    expect(game.opponentId, '0a8eca22-9700-11e1-8014-000000000000');
    expect(game.opponentKey, '0a8eca22-9700-11e1-8014-000000000000');
    // Identifiant du joueur et classement de l'adversaire.
    expect(game.playerId, 'aaaa-alice');
    expect(game.opponentRating, 1480);
    final kept = CountryGame.fromJson(game.toJson());
    expect(kept.playerId, game.playerId);
    expect(kept.opponentRating, 1480);
    // Gardé dans le stockage local.
    expect(CountryGame.fromJson(game.toJson()).opponentId, game.opponentId);
  });

  test('sans identifiant : clé = pseudo en minuscules', () async {
    final game = await parse(_game());
    expect(game.opponentId, isNull);
    expect(game.opponentKey, 'bob');
  });
}
