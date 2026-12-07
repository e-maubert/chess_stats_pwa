import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:chess_stats_pwa/models/blunder.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/chess_engine.dart';
import 'package:chess_stats_pwa/services/eval_store.dart';
import 'package:chess_stats_pwa/services/game_analysis_runner.dart';
import 'package:chess_stats_pwa/services/game_move_analyzer.dart';
import 'package:chess_stats_pwa/services/game_repository.dart';
import 'package:chess_stats_pwa/services/game_store.dart';
import 'package:chess_stats_pwa/services/monthly_games_source.dart';
import 'package:chess_stats_pwa/services/move_classification_service.dart';
import 'package:chess_stats_pwa/services/shared_eval_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sembast/sembast_memory.dart';

const _moves = '1. e4 {[%clk 0:03:00]} 1... e5 {[%clk 0:03:00]} 2. Nf3 {[%clk 0:02:59]} 1-0';
const _url = 'https://www.chess.com/game/live/123456789';

CountryGame _game({bool withMoves = false}) => CountryGame(
      opponent: 'bob',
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

    SharedEvalStore shared(List<PositionAnalysis>? stored) => SharedEvalStore(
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
      expect(calls, ['get_game_evals', 'save_game_eval']);
      expect(bodies.first, {
        'ids': ['live/123456789'],
        'engine': 'sf19-lite/100ms/d18'
      });
      expect(bodies.last['game_id'], 'live/123456789');
      expect((bodies.last['positions'] as List).length, 4);
      expect(_Channel.analyses, 4); // chaque position, au moteur
    });

    test('analyse relue et vérifiée : 2 positions seulement, rien de renvoyé', () async {
      expect(await run(shared(_enginePositions())), isNotNull);
      expect(calls, ['get_game_evals']);
      expect(_Channel.analyses, GameMoveAnalyzer.verifiedPositions);
    });

    test('analyse relue contredite : signalée, recalculée et renvoyée', () async {
      expect(await run(shared(_enginePositions(cp: 600, best: 'h2h3'))), isNotNull);
      expect(calls, ['get_game_evals', 'report_game_eval', 'save_game_eval']);
    });
  });
}
