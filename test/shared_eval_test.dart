import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:chess_stats_pwa/models/blunder.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/move_quality.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/chess_engine.dart';
import 'package:chess_stats_pwa/services/eval_store.dart';
import 'package:chess_stats_pwa/services/game_analysis_runner.dart';
import 'package:chess_stats_pwa/services/game_move_analyzer.dart';
import 'package:chess_stats_pwa/services/game_repository.dart';
import 'package:chess_stats_pwa/services/game_store.dart';
import 'package:chess_stats_pwa/services/monthly_games_source.dart';
import 'package:chess_stats_pwa/services/move_classification_service.dart';
import 'package:chess_stats_pwa/services/player_profile_service.dart';
import 'package:chess_stats_pwa/services/shared_eval_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sembast/sembast_memory.dart';

const _moves = '1. e4 {[%clk 0:03:00]} 1... e5 {[%clk 0:03:00]} 2. Nf3 {[%clk 0:02:59]} 1-0';
const _url = 'https://www.chess.com/game/live/123456789';

const _alice = '0a8eca22-9700-11e1-8014-00000000000a';
const _bob = '0a8eca22-9700-11e1-8014-00000000000b';

CountryGame _game({bool withMoves = false, bool ids = true}) => CountryGame(
      opponent: 'bob',
      playerId: ids ? _alice : null,
      opponentId: ids ? _bob : null,
      rating: 1450,
      opponentRating: 1500,
      timeClass: 'blitz',
      result: 'win',
      playerColor: 'white',
      opening: 'Kings-Pawn',
      endTime: DateTime.utc(2026, 11, 5, 12),
      url: _url,
      moves: withMoves ? _moves : null,
    );

class _Source implements MonthlyGamesSource {
  @override
  Future<Map<YearMonth, List<CountryGame>>> fetchMonths(String username, List<YearMonth> months) async => {
        for (final month in months) month: [if (month == const YearMonth(2026, 11)) _game(withMoves: true)],
      };
}

/// Moteur factice : toujours égal, meilleur coup a2a3 ; compte les analyses.
class _Channel implements UciChannel {
  static int analyses = 0;
  final _controller = StreamController<String>.broadcast();

  @override
  Stream<String> get lines => _controller.stream;

  @override
  void send(String command) {
    if (command.startsWith('go')) analyses++;
    final answer = switch (command) {
      'uci' => ['uciok'],
      'isready' => ['readyok'],
      final go when go.startsWith('go') => ['info depth 5 multipv 1 score cp 0 pv a2a3', 'bestmove a2a3'],
      _ => const <String>[],
    };
    scheduleMicrotask(() => answer.forEach(_controller.add));
  }

  @override
  void close() {}
}

/// Positions de [_moves] telles que le moteur factice les donne.
List<PositionAnalysis> _enginePositions({int cp = 0, String best = 'a2a3'}) =>
    [for (var i = 0; i < 4; i++) PositionAnalysis(cp, bestUci: best)];

void main() {
  group('SharedEvalStore', () {
    test('identifiant de partie tiré de l\'adresse chess.com', () {
      expect(SharedEvalStore.gameId('https://www.chess.com/game/live/123456789'), 'live/123456789');
      expect(SharedEvalStore.gameId('https://www.chess.com/game/daily/42?move=3'), 'daily/42');
      expect(SharedEvalStore.gameId('https://www.chess.com/game/live/12abc'), isNull);
      expect(SharedEvalStore.gameId(null), isNull);
    });

    test('positions encodées puis relues à l\'identique', () {
      final positions = [
        const PositionAnalysis(20, bestUci: 'e2e4', book: false),
        const PositionAnalysis(-35, bestUci: 'e7e5', secondCp: -50, book: true),
        const PositionAnalysis(1000, mate: true),
      ];
      final decoded = SharedEvalStore.decode(jsonDecode(jsonEncode(SharedEvalStore.encode(positions))))!;
      expect(SharedEvalStore.encode(decoded), SharedEvalStore.encode(positions));
      expect(decoded[1].book, isTrue);
      expect(decoded[2].mate, isTrue);
    });

    test('forme inattendue : rien', () {
      expect(SharedEvalStore.decode('x'), isNull);
      expect(SharedEvalStore.decode([
        [1, 'e2e4', null]
      ]), isNull);
      expect(SharedEvalStore.decode([
        ['1', 'e2e4', null, 0]
      ]), isNull);
    });
  });

  group('GameAnalysisRunner.scoreRows', () {
    final replay = MoveClassificationService.replay(_moves)!;
    final positions = [
      const PositionAnalysis(20, bestUci: 'e2e4'),
      const PositionAnalysis(30, bestUci: 'e7e5'),
      const PositionAnalysis(30, bestUci: 'g1f3'),
      // 2. Cf3 : gaffe des blancs.
      const PositionAnalysis(-600, bestUci: 'b8c6'),
    ];
    final accuracy =
        GameMoveAnalyzer.withFunction((_) async => null).classify(replay, _moves, positions, white: true).accuracy!;

    test('un camp par joueur identifié, résultats vus de chaque camp', () {
      final rows = GameAnalysisRunner.scoreRows(_game(), 'live/1', 'moteur', accuracy);
      expect([for (final row in rows) row.color], ['w', 'b']);
      // Les noirs ont eu une position gagnante, mais ont perdu.
      expect(rows[1].stats.moments.winning, isTrue);
      expect(rows[1].stats.moments.converted, isFalse);
      // Les blancs ont fait une gaffe en 2 coups.
      expect(rows[0].stats.moments.moves, 2);
      expect(rows[0].stats.moments.blunders, 1);
    });

    test('identifiant inconnu : camp laissé de côté', () {
      expect(GameAnalysisRunner.scoreRows(_game(ids: false), 'live/1', 'moteur', accuracy), isEmpty);
    });

    test('composantes encodées puis comparées', () {
      final stats = SharedEvalStore.encodeStats(GameAnalysisRunner.scoreRows(_game(), 'live/1', 'moteur', accuracy)[0].stats);
      expect(SharedEvalStore.sameStats(jsonDecode(jsonEncode(stats)), stats), isTrue);
      expect(SharedEvalStore.sameStats({...stats, 'pn': 3}, stats), isFalse);
      expect(SharedEvalStore.sameStats('x', stats), isFalse);
    });
  });

  group('GameMoveAnalyzer.verify', () {
    final replay = MoveClassificationService.replay(_moves)!;
    GameMoveAnalyzer analyzer(List<String> asked) => GameMoveAnalyzer.withFunction((fen) async {
          asked.add(fen);
          return const PositionAnalysis(0, bestUci: 'a2a3');
        }, random: Random(1));

    test('analyse conforme : 2 positions réanalysées', () async {
      final asked = <String>[];
      expect(await analyzer(asked).verify(replay, _enginePositions()), isTrue);
      expect(asked.length, GameMoveAnalyzer.verifiedPositions);
    });

    test('autre meilleur coup mais évaluation proche : acceptée', () async {
      expect(await analyzer([]).verify(replay, _enginePositions(cp: 100, best: 'h2h3')), isTrue);
    });

    test('autre meilleur coup et évaluation éloignée : refusée', () async {
      expect(await analyzer([]).verify(replay, _enginePositions(cp: 400, best: 'h2h3')), isFalse);
    });

    test('nombre de positions différent : refusée sans moteur', () async {
      final asked = <String>[];
      expect(await analyzer(asked).verify(replay, _enginePositions().sublist(1)), isFalse);
      expect(asked, isEmpty);
    });
  });

  group('GameAnalysisRunner et base partagée', () {
    late List<String> calls;
    late List<Map<String, dynamic>> bodies;

    SharedEvalStore shared(List<PositionAnalysis>? stored, {List<Map<String, Object?>> scores = const []}) => SharedEvalStore(
          url: 'https://projet.supabase.co',
          key: 'cle',
          client: MockClient((request) async {
            final function = request.url.pathSegments.last;
            calls.add(function);
            bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
            if (function == 'get_game_evals') {
              return http.Response(
                  jsonEncode([
                    if (stored != null) {'game_id': 'live/123456789', 'positions': SharedEvalStore.encode(stored)}
                  ]),
                  200);
            }
            if (function == 'get_game_scores') return http.Response(jsonEncode(scores), 200);
            return http.Response('', 204);
          }),
        );

    Future<GameMoveAnalysis?> run(SharedEvalStore store) async {
      final runner = GameAnalysisRunner(
        username: 'alice',
        repository: GameRepository(store: GameStore(newDatabaseFactoryMemory()), source: _Source()),
        store: EvalStore(newDatabaseFactoryMemory()),
        shared: store,
        engineFactory: () => ChessEngine(open: _Channel.new),
      );
      GameMoveAnalysis? result;
      await runner.run([_game()], cancelled: () => false, onResult: (_, analysis) => result = analysis);
      await Future<void>.delayed(Duration.zero);
      return result;
    }

    setUp(() {
      calls = [];
      bodies = [];
      _Channel.analyses = 0;
    });

    test('analyse absente : calculée ici puis envoyée', () async {
      expect(await run(shared(null)), isNotNull);
      expect(calls, ['get_game_evals', 'save_game_eval', 'save_game_scores']);
      expect(bodies.first, {
        'ids': ['live/123456789'],
        'engine': 'sf19-lite/100ms/d18'
      });
      expect(bodies[1]['game_id'], 'live/123456789');
      expect((bodies[1]['positions'] as List).length, 4);
      expect(_Channel.analyses, 4); // chaque position, au moteur
      // Les deux camps, après les positions.
      final rows = bodies.last['entries'] as List;
      expect([for (final row in rows) (row['color'], row['player_id'], row['rating'])], [
        ('w', _alice, 1450),
        ('b', _bob, 1500),
      ]);
      expect(rows.first['played_on'], '2026-11-05');
      expect(rows.first['time_class'], 'blitz');
      // Qualité des coups de chaque camp : 2 coups des blancs, 1 des noirs.
      for (final (row, moves) in [(rows.first, 2), (rows.last, 1)]) {
        final qualities = row['qualities'] as Map;
        expect(qualities['v'], MoveClassificationService.version);
        expect((qualities['q'] as List).length, MoveQuality.values.length);
        expect((qualities['q'] as List).cast<int>().fold<int>(0, (sum, count) => sum + count), moves);
      }
    });

    test('analyse relue et vérifiée : 2 positions seulement, rien de renvoyé', () async {
      expect(await run(shared(_enginePositions())), isNotNull);
      // Composantes absentes : envoyées.
      expect(calls, ['get_game_evals', 'get_game_scores', 'save_game_scores']);
      expect(_Channel.analyses, GameMoveAnalyzer.verifiedPositions);
    });

    test('analyse relue contredite : signalée, recalculée et renvoyée', () async {
      expect(await run(shared(_enginePositions(cp: 600, best: 'h2h3'))), isNotNull);
      expect(calls, ['get_game_evals', 'get_game_scores', 'report_game_eval', 'save_game_eval', 'save_game_scores']);
    });

    /// Lignes que l'app calcule pour la partie, telles que la table les rend.
    Future<List<Map<String, Object?>>> expectedRows() async {
      await run(shared(_enginePositions()));
      final rows = (bodies.last['entries'] as List).cast<Map<String, dynamic>>();
      calls.clear();
      bodies.clear();
      return [
        for (final row in rows)
          {
            'game_id': row['game_id'],
            'color': row['color'],
            'player_id': row['player_id'],
            'stats': row['stats'],
            'qualities': row['qualities'],
          }
      ];
    }

    test('composantes gardées identiques : ni envoi ni signalement', () async {
      final rows = await expectedRows();
      expect(await run(shared(_enginePositions(), scores: rows)), isNotNull);
      expect(calls, ['get_game_evals', 'get_game_scores']);
    });

    test('composantes gardées différentes : signalées', () async {
      final rows = await expectedRows();
      final stats = Map<String, Object?>.from(rows.first['stats'] as Map)..['m'] = [1, 1, 0, 0, 0, 0, 2, 0];
      rows.first['stats'] = stats;
      expect(await run(shared(_enginePositions(), scores: rows)), isNotNull);
      expect(calls, ['get_game_evals', 'get_game_scores', 'report_game_score']);
      expect(bodies.last, {'game_id': 'live/123456789', 'engine': 'sf19-lite/100ms/d18', 'version': 1, 'color': 'w'});
    });

    test("lignes d'avant les qualités : renvoyées pour les compléter", () async {
      final rows = await expectedRows();
      for (final row in rows) {
        row['qualities'] = null;
      }
      expect(await run(shared(_enginePositions(), scores: rows)), isNotNull);
      expect(calls, ['get_game_evals', 'get_game_scores', 'save_game_scores']);
      expect([for (final row in bodies.last['entries'] as List) row['qualities']], everyElement(isNotNull));
    });

    test('qualités gardées différentes : signalées', () async {
      final rows = await expectedRows();
      final qualities = Map<String, Object?>.from(rows.first['qualities'] as Map);
      qualities['q'] = [for (final _ in MoveQuality.values) 0];
      rows.first['qualities'] = qualities;
      expect(await run(shared(_enginePositions(), scores: rows)), isNotNull);
      expect(calls, ['get_game_evals', 'get_game_scores', 'report_game_score']);
    });

    test("qualités d'une autre version des règles : ni envoi ni signalement", () async {
      final rows = await expectedRows();
      for (final row in rows) {
        row['qualities'] = {'v': MoveClassificationService.version + 1, 'q': <int>[]};
      }
      expect(await run(shared(_enginePositions(), scores: rows)), isNotNull);
      expect(calls, ['get_game_evals', 'get_game_scores']);
    });
  });

  group('Joueurs du même niveau', () {
    Map<String, Object> row({Object s1 = 820.5}) => {
          'players': 12, 'games': 20, 's0': 900, 's1': s1, 's2': '300.25', //
          'n0': 10, 'n1': 10, 'n2': 4, 'ps': 50, 'pn': 1, 'timed': 20, 'pressured': 5,
          'winning': 10, 'converted': 7, 'losing': 8, 'saved': 2, 'chances': 30, 'taken': 15,
          'moves': 600, 'blunders': 18,
        };

    test('lit la ligne de level_profile, sommes en texte comprises', () {
      final level = LevelProfile.fromJson(row(s1: '820.5'))!;
      expect(level.players, 12);
      expect(level.games, 20);
      expect(level.totals.sums, [900, 820.5, 300.25]);
      expect(level.totals.momentGames, 20);
      final scores = level.scores;
      expect(scores[ProfileAxis.conversion], closeTo(70, 1e-9));
      expect(scores[ProfileAxis.tactics], closeTo(50, 1e-9));
      // Moins de 15 coups notés en finale : pas de note.
      expect(scores[ProfileAxis.endgame], isNull);
      expect(LevelProfile.fromJson({'players': 1}), isNull);
    });

    test('appelle level_profile avec le niveau demandé', () async {
      Map<String, dynamic>? sent;
      final store = SharedEvalStore(
        url: 'https://example.supabase.co',
        key: 'key',
        client: MockClient((request) async {
          expect(request.url.path, '/rest/v1/rpc/level_profile');
          sent = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(jsonEncode([row()]), 200);
        }),
      );
      final level = await store.levelProfile(
          timeClass: 'blitz', rating: 1500, width: 150, days: 90, perPlayer: 30, exclude: _alice);
      expect(level?.players, 12);
      expect(sent, {
        'time_class': 'blitz',
        'version': PlayerProfileService.statsVersion,
        'rating': 1500,
        'width': 150,
        'days': 90,
        'per_player': 30,
        'exclude': _alice,
      });
    });

    test('lit la ligne de level_move_quality', () {
      final level = LevelMoveQuality.fromJson({
        'players': 11,
        'games': '250',
        'counts': [5, 0, 3, 2, 400, 100, 60, 30, 10, 5, 8],
      })!;
      expect(level.players, 11);
      expect(level.games, 250);
      expect(level.counts.total, 623);
      expect(level.counts[MoveQuality.blunder], 8);
      expect(level.counts[MoveQuality.genius], 0);
      expect(LevelMoveQuality.fromJson({'players': 1, 'games': 1, 'counts': [1, 2]}), isNull);
    });

    test('appelle level_move_quality avec le niveau demandé', () async {
      Map<String, dynamic>? sent;
      final store = SharedEvalStore(
        url: 'https://example.supabase.co',
        key: 'key',
        client: MockClient((request) async {
          expect(request.url.path, '/rest/v1/rpc/level_move_quality');
          sent = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
              jsonEncode([
                {'players': 12, 'games': 40, 'counts': List.filled(11, 1)}
              ]),
              200);
        }),
      );
      final level = await store.levelMoveQuality(
          timeClass: 'rapid', rating: 1200, width: 150, days: 90, perPlayer: 30, exclude: _alice);
      expect(level?.counts.total, 11);
      expect(sent, {
        'time_class': 'rapid',
        'version': PlayerProfileService.statsVersion,
        'quality_version': MoveClassificationService.version,
        'rating': 1200,
        'width': 150,
        'days': 90,
        'per_player': 30,
        'exclude': _alice,
      });
    });

    test('base injoignable : null', () async {
      final store = SharedEvalStore(
        url: 'https://example.supabase.co',
        key: 'key',
        client: MockClient((request) async => http.Response('', 404)),
      );
      expect(
          await store.levelMoveQuality(timeClass: 'blitz', rating: 1500, width: 150, days: 90, perPlayer: 30), isNull);
    });
  });
}
