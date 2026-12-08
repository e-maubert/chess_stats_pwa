import 'dart:convert';

import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/chess_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _game(int id, {String? rules, int rating = 3400}) => {
      'url': 'https://www.chess.com/game/live/$id',
      'time_class': 'blitz',
      'time_control': '180',
      'rated': true,
      'end_time': 1764000000 + id,
      if (rules != null) 'rules': rules,
      'white': {'username': 'Alice', 'rating': rating, 'result': 'win'},
      'black': {'username': 'Bob', 'rating': 3300, 'result': 'resigned'},
    };

void main() {
  test('variantes (Chess960, Crazyhouse…) écartées : classement à part', () async {
    final client = MockClient((request) async => http.Response(
          jsonEncode({
            'games': [
              _game(1, rules: 'chess'),
              _game(2, rules: 'chess960', rating: 2880),
              _game(3, rules: 'crazyhouse', rating: 2500),
              // Champ absent : échecs classiques.
              _game(4),
            ],
          }),
          200,
        ));
    const month = YearMonth(2026, 11);
    final games = (await ChessApiService(client: client).fetchMonths('alice', [month]))[month]!;
    expect(games.map((g) => g.url), ['https://www.chess.com/game/live/1', 'https://www.chess.com/game/live/4']);
    expect(games.map((g) => g.rating), everyElement(3400));
  });
}
