import 'package:chess_stats_pwa/models/accuracy_profile.dart';
import 'package:chess_stats_pwa/models/blunder.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/move_quality.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/blunder_stats_service.dart';
import 'package:chess_stats_pwa/services/chess_engine.dart';
import 'package:chess_stats_pwa/services/eval_store.dart';
import 'package:chess_stats_pwa/services/game_analysis_runner.dart';
import 'package:chess_stats_pwa/services/game_repository.dart';
import 'package:chess_stats_pwa/services/game_store.dart';
import 'package:chess_stats_pwa/services/monthly_games_source.dart';
import 'package:chess_stats_pwa/viewmodels/blunder_stats_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

final _now = DateTime.utc(2026, 11, 30, 12);

CountryGame _game(int day, {String timeClass = 'blitz', bool rated = true, int? baseTime = 180}) => CountryGame(
      opponent: 'bob',
      timeClass: timeClass,
      result: 'win',
      playerColor: 'white',
      opening: 'Kings-Pawn',
      endTime: DateTime.utc(2026, 11, day, 12),
      rated: rated,
      baseTime: baseTime,
      url: 'https://chess.com/game/$day$timeClass',
    );

Blunder _blunder(BlunderCost cost, {BlunderMotif? motif, double? clock, bool thrownWin = false}) => Blunder(
      fen: 'f',
      ply: 20,
      uci: 'e2e4',
      cost: cost,
      motif: motif,
      phase: GamePhase.middlegame,
      clock: clock,
      thrownWin: thrownWin,
    );

/// Source qui échoue : aucune partie ne doit être téléchargée.
class _NoSource implements MonthlyGamesSource {
  @override
  Future<Map<YearMonth, List<CountryGame>>> fetchMonths(String username, List<YearMonth> months) =>
      throw StateError('téléchargement inattendu');
}

void main() {
  group('BlunderStatsService', () {
    test('pressé par le temps : moins de 10 % du temps initial, sinon 10 s', () {
      expect(BlunderStatsService.underTimePressure(_blunder(BlunderCost.queen, clock: 17), _game(1)), isTrue);
      expect(BlunderStatsService.underTimePressure(_blunder(BlunderCost.queen, clock: 19), _game(1)), isFalse);
      expect(BlunderStatsService.underTimePressure(_blunder(BlunderCost.queen, clock: 9), _game(1, baseTime: null)),
          isTrue);
      expect(BlunderStatsService.underTimePressure(_blunder(BlunderCost.queen), _game(1)), isFalse);
    });

    test('catégories de la plus fréquente à la moins fréquente, « autre » en dernier', () {
      final stats = BlunderStatsService.summarize({
        _game(1): [
          _blunder(BlunderCost.other),
          _blunder(BlunderCost.other),
          _blunder(BlunderCost.other),
          _blunder(BlunderCost.rook, motif: BlunderMotif.fork, clock: 5),
        ],
        _game(2): [
          _blunder(BlunderCost.queen, motif: BlunderMotif.hangingPiece, thrownWin: true),
          _blunder(BlunderCost.queen, motif: BlunderMotif.hangingPiece, clock: 60),
        ],
        _game(3): [],
      });
      expect(stats.games, 3);
      expect(stats.total, 6);
      expect([
        for (final (cost, list) in stats.byCost) (cost, list.length)
      ], [
        (BlunderCost.queen, 2),
        (BlunderCost.rook, 1),
        (BlunderCost.other, 3),
      ]);
      expect([for (final (motif, _) in stats.byMotif) motif], [BlunderMotif.hangingPiece, BlunderMotif.fork]);
      expect(stats.timed, 2);
      expect(stats.underTimePressure.length, 1);
      expect(stats.thrownWins.length, 1);
      expect(stats.byPhase[GamePhase.middlegame]!.length, 6);
      expect(stats.byPhase[GamePhase.endgame], isEmpty);
      // Parties de la plus récente à la plus ancienne.
      expect(stats.blunders.first.game.endTime!.day, 2);
    });
  });

  group('BlunderStatsViewModel', () {
    test('cadence la plus jouée en parties classées sur 3 mois, 30 dernières parties', () {
      final games = [
        for (var day = 1; day <= 28; day++) ...[_game(day), _game(day, timeClass: 'rapid', rated: day.isEven)],
        _game(29, rated: false),
        for (var day = 1; day <= 5; day++) _game(day, timeClass: 'bullet'),
      ];
      final (timeClass, targets) = BlunderStatsViewModel.select(games, _now);
      expect(timeClass, 'blitz');
      expect(targets.length, 28);
      expect(targets.first.endTime!.day, 28);
      expect(BlunderStatsViewModel.select(const [], _now), (null, const <CountryGame>[]));
    });

    test('analyses gardées (par la carte « Qualité des coups ») relues sans recalcul', () async {
      final store = EvalStore(newDatabaseFactoryMemory());
      final games = [for (var day = 1; day <= 3; day++) _game(day)];
      for (final game in games) {
        await store.putMoveAnalysis(
          GameAnalysisRunner.key(game),
          GameMoveAnalysis(const MoveQualityCounts({MoveQuality.blunder: 1}), [_blunder(BlunderCost.queen)], _accuracy),
          end: game.endTime,
        );
      }
      final viewModel = BlunderStatsViewModel(
        games,
        now: _now,
        username: 'alice',
        repository: GameRepository(store: GameStore(newDatabaseFactoryMemory()), source: _NoSource()),
        store: store,
        engineFactory: () => throw StateError('moteur inattendu') as ChessEngine,
      );
      await viewModel.start();
      expect(viewModel.failed, isFalse);
      expect(viewModel.complete, isTrue);
      expect(viewModel.analysedGames, 3);
      expect(viewModel.stats.total, 3);
      expect(viewModel.stats.byCost.single.$1, BlunderCost.queen);
      expect(viewModel.profile.games, 3);
      viewModel.dispose();
    });

    test('analyses gardées sans la précision des coups ni les évaluations (profil) : refaites', () async {
      final store = EvalStore(newDatabaseFactoryMemory());
      final game = _game(1);
      await store.putMoveAnalysis(
        GameAnalysisRunner.key(game),
        GameMoveAnalysis(const MoveQualityCounts({MoveQuality.blunder: 1}), [_blunder(BlunderCost.queen)]),
        end: game.endTime,
      );
      final viewModel = BlunderStatsViewModel(
        [game],
        now: _now,
        username: 'alice',
        repository: GameRepository(store: GameStore(newDatabaseFactoryMemory()), source: _NoSource()),
        store: store,
        engineFactory: () => throw StateError('moteur inattendu') as ChessEngine,
      );
      await viewModel.start();
      // L'ancienne analyse n'est pas reprise : les coups sont redemandés
      // (ici, téléchargement impossible).
      expect(viewModel.failed, isTrue);
      expect(viewModel.analysedGames, 0);
      viewModel.dispose();
    });
  });
}

const _accuracy = GameAccuracy(
  SideAccuracy(sums: [90, 0, 0], counts: [1, 0, 0]),
  SideAccuracy(sums: [80, 0, 0], counts: [1, 0, 0]),
  white: true,
  evals: [0, 20],
);
