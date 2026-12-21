import 'dart:async';

import 'package:chess_stats_pwa/models/blunder.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/move_quality.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/chess_engine.dart';
import 'package:chess_stats_pwa/services/eval_store.dart';
import 'package:chess_stats_pwa/services/game_analysis_runner.dart';
import 'package:chess_stats_pwa/services/game_repository.dart';
import 'package:chess_stats_pwa/services/game_store.dart';
import 'package:chess_stats_pwa/services/monthly_games_source.dart';
import 'package:chess_stats_pwa/viewmodels/move_quality_viewmodel.dart';
import 'package:chess_stats_pwa/viewmodels/stats_filter_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

const _moves = '1. e4 {[%clk 0:03:00]} 1... e5 {[%clk 0:03:00]} 2. Nf3 {[%clk 0:02:59]} 1-0';

CountryGame _game(int day, {String timeClass = 'blitz', bool withMoves = false}) => CountryGame(
      opponent: 'bob',
      timeClass: timeClass,
      result: 'win',
      playerColor: 'white',
      opening: 'Kings-Pawn',
      endTime: DateTime.utc(2026, 11, day, 12),
      url: 'https://chess.com/game/$day$timeClass',
      moves: withMoves ? _moves : null,
    );

/// Source factice : les parties de [games], avec leurs coups.
class _Source implements MonthlyGamesSource {
  final List<CountryGame> games;
  _Source(this.games);

  @override
  Future<Map<YearMonth, List<CountryGame>>> fetchMonths(String username, List<YearMonth> months) async => {
        for (final month in months)
          month: [
            for (final game in games)
              if (YearMonth.of(game.endTime!) == month)
                _game(game.endTime!.day, timeClass: game.timeClass, withMoves: true)
          ],
      };
}

/// Moteur factice : toujours égal, meilleur coup inconnu.
class _Channel implements UciChannel {
  final _controller = StreamController<String>.broadcast();

  @override
  Stream<String> get lines => _controller.stream;

  @override
  void send(String command) {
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

Future<void> _settle(MoveQualityViewModel viewModel) async {
  for (var i = 0; i < 200 && (viewModel.running || !viewModel.complete); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  late List<CountryGame> games;
  late EvalStore store;
  late TimeClassViewModel timeClass;

  MoveQualityViewModel create() => MoveQualityViewModel(
        games,
        username: 'alice',
        repository: GameRepository(store: GameStore(newDatabaseFactoryMemory()), source: _Source(games)),
        store: store,
        engineFactory: () => ChessEngine(open: _Channel.new),
        timeClassFilter: timeClass,
      );

  setUp(() {
    games = [for (var day = 1; day <= 20; day++) _game(day), for (var day = 1; day <= 3; day++) _game(day, timeClass: 'rapid')];
    store = EvalStore(newDatabaseFactoryMemory());
    timeClass = TimeClassViewModel();
  });

  test('tranche de 15 parties, les plus récentes ; +15 = les restantes', () async {
    final viewModel = create();
    expect(viewModel.targets.length, 15);
    expect(viewModel.targets.first.endTime!.day, 20);
    expect(viewModel.remainingGames, 8);
    expect(viewModel.blundersPerGame, isNull);

    viewModel.startIfNew();
    await _settle(viewModel);
    expect(viewModel.analysedGames, 15);
    // 2 coups des blancs (e4, Nf3) par partie.
    expect(viewModel.counts.total, 30);
    expect(viewModel.blundersPerGame, viewModel.counts[MoveQuality.blunder] / 15);
    // 1 coup des noirs (e5) par partie : celui de l'adversaire.
    expect(viewModel.opponentCounts.total, 15);
    expect(viewModel.nextBatch, 8);

    viewModel.more();
    await _settle(viewModel);
    expect(viewModel.analysedGames, 23);
    expect(viewModel.nextBatch, 0);
    viewModel.dispose();
  });

  test('filtre de cadence : nouvelle tranche, résultats gardés réutilisés', () async {
    final viewModel = create()..start();
    await _settle(viewModel);
    timeClass.select('rapid');
    await _settle(viewModel);
    expect(viewModel.targets.length, 3);
    expect(viewModel.analysedGames, 3);
    viewModel.dispose();

    // Nouvelle visite : tout est relu dans le stockage, sans moteur.
    final again = MoveQualityViewModel(
      games,
      username: 'alice',
      repository: GameRepository(store: GameStore(newDatabaseFactoryMemory()), source: _Source(const [])),
      store: store,
      engineFactory: () => throw StateError('moteur inutile'),
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(again.analysedGames, 15);
    expect(again.complete, isTrue);
    again.dispose();
  });

  test('interrompre puis reprendre', () async {
    final viewModel = create()..start();
    viewModel.stop();
    expect(viewModel.running, isFalse);
    expect(viewModel.active, isFalse);
    expect(viewModel.stopped, isTrue);
    // Pas de relance automatique après une interruption.
    viewModel.startIfNew();
    expect(viewModel.active, isFalse);
    expect(viewModel.stopped, isTrue);
    viewModel.start();
    await _settle(viewModel);
    expect(viewModel.analysedGames, 15);
    viewModel.dispose();
  });

  test("analyse gardée sans les coups de l'adversaire : refaite", () async {
    final game = games.firstWhere((game) => game.endTime!.day == 20 && game.timeClass == 'blitz');
    const counts = MoveQualityCounts({MoveQuality.perfect: 2});
    await store.putMoveAnalysis(GameAnalysisRunner.key(game), const GameMoveAnalysis(counts));
    final viewModel = create()..start();
    await _settle(viewModel);
    expect(viewModel.targets.first, game);
    expect(viewModel.analysedGames, 15);
    expect(viewModel.opponentCounts.total, 15);
    final kept = await store.getMoveAnalysis(GameAnalysisRunner.key(game));
    expect(kept!.opponentCounts!.total, 1);
    viewModel.dispose();
  });

  test("coups de l'adversaire gardés et relus", () async {
    final key = EvalStore.moveQualityKey('g', white: true);
    await store.putMoveAnalysis(
      key,
      const GameMoveAnalysis(
        MoveQualityCounts({MoveQuality.perfect: 3}),
        [],
        null,
        MoveQualityCounts({MoveQuality.blunder: 1, MoveQuality.decent: 2}),
      ),
    );
    final kept = (await store.getMoveAnalysis(key))!;
    expect(kept.opponentCounts![MoveQuality.blunder], 1);
    expect(kept.opponentCounts!.total, 3);
  });

  test('niveau : cadence choisie, ou la seule des parties visées', () {
    final viewModel = MoveQualityViewModel(
      games,
      username: 'alice',
      repository: GameRepository(store: GameStore(newDatabaseFactoryMemory()), source: _Source(games)),
      timeClassFilter: timeClass,
      levelRatings: const {'blitz': 1500, 'rapid': 1300},
    );
    // Les 15 plus récentes sont toutes en blitz.
    expect(viewModel.levelTimeClass, 'blitz');
    expect(viewModel.levelRating, 1500);
    timeClass.select('rapid');
    expect(viewModel.levelTimeClass, 'rapid');
    expect(viewModel.levelRating, 1300);
    viewModel.dispose();

    // Cadences mêlées, aucune choisie : pas de comparaison de niveau.
    final mixed = MoveQualityViewModel(
      [_game(1), _game(2, timeClass: 'rapid')],
      username: 'alice',
      repository: GameRepository(store: GameStore(newDatabaseFactoryMemory()), source: _Source(const [])),
      timeClassFilter: TimeClassViewModel(),
      levelRatings: const {'blitz': 1500},
    );
    expect(mixed.levelTimeClass, isNull);
    expect(mixed.levelRating, isNull);
    mixed.dispose();
  });

  test('purge : parties trop anciennes et anciennes règles', () async {
    final key = EvalStore.moveQualityKey('old', white: true);
    final recent = EvalStore.moveQualityKey('recent', white: true);
    const counts = MoveQualityCounts({MoveQuality.perfect: 3});
    await store.putMoveAnalysis(key, const GameMoveAnalysis(counts), end: DateTime.utc(2026, 1, 1));
    await store.putMoveAnalysis(recent, const GameMoveAnalysis(counts), end: DateTime.utc(2026, 11, 1));
    await store.purgeMoveQualities(DateTime.utc(2026, 8, 1));
    expect(await store.getMoveAnalysis(key), isNull);
    expect((await store.getMoveAnalysis(recent))!.counts[MoveQuality.perfect], 3);
  });
}
