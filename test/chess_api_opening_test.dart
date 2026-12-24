import 'dart:convert';

import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/chess_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _game(String moves) => {
      'url': 'https://www.chess.com/game/live/1',
      'time_class': 'blitz',
      'time_control': '180',
      'rated': true,
      'end_time': 1764000000,
      'eco': 'https://www.chess.com/openings/Indian-Game-2.Bf4-e6-3.e3-d5-4.Nf3',
      'pgn': '[Event "Live Chess"]\n[ECO "A45"]\n\n$moves 1-0\n',
      'white': {'username': 'Alice', 'rating': 1500, 'result': 'win'},
      'black': {'username': 'Bob', 'rating': 1500, 'result': 'resigned'},
    };

void main() {
  test('ouverture nommée d\'après les coups joués, pas la position atteinte', () async {
    final client = MockClient((_) async => http.Response(
          jsonEncode({
            'games': [
              _game('1. d4 1... d5 2. Bf4 2... Nf6 3. Nf3 3... e6 4. e3'),
              _game('1. d4 1... Nf6 2. Bf4 2... e6 3. e3 3... d5 4. Nf3'),
            ],
          }),
          200,
        ));
    const month = YearMonth(2026, 12);
    final games = (await ChessApiService(client: client).fetchMonths('bob', [month]))[month]!;
    expect(games.map((g) => g.opening), ['Queens-Pawn', 'Indian-Game']);
  });
}
