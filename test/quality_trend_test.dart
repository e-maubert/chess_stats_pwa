import 'package:chess_stats_pwa/models/accuracy_profile.dart';
import 'package:chess_stats_pwa/models/blunder.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/move_quality.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/eval_store.dart';
import 'package:chess_stats_pwa/services/game_analysis_runner.dart';
import 'package:chess_stats_pwa/services/game_repository.dart';
import 'package:chess_stats_pwa/services/game_store.dart';
import 'package:chess_stats_pwa/services/monthly_games_source.dart';
import 'package:chess_stats_pwa/services/quality_trend_service.dart';
import 'package:chess_stats_pwa/viewmodels/quality_trend_viewmodel.dart';
import 'package:chess_stats_pwa/viewmodels/stats_filter_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

final _now = DateTime.utc(2026, 12, 21, 12);

/// Semaines sur 3 mois.
const _weeks = 13;

/// Partie terminée [hours] heures avant [_now].
CountryGame _game(int hours, {String timeClass = 'blitz', int? opponentRating = 1500}) => CountryGame(
      opponent: 'bob',
      timeClass: timeClass,
      result: 'win',
      playerColor: 'white',
      opening: 'Kings-Pawn',
      endTime: _now.subtract(Duration(hours: hours)),
      url: 'https://chess.com/game/$hours$timeClass',
      opponentRating: opponentRating,
      rated: true,
    );

/// Analyse d'une partie : [player] et [opponent] de précision moyenne, sur
/// [moves] coups chacun.
GameMoveAnalysis _analysis(double player, double opponent, {int moves = 10}) => GameMoveAnalysis(
      MoveQualityCounts.empty,
      const [],
      GameAccuracy(
        SideAccuracy(sums: [player * moves, 0, 0], counts: [moves, 0, 0]),
        SideAccuracy(sums: [opponent * moves, 0, 0], counts: [moves, 0, 0]),
      ),
      MoveQualityCounts.empty,
    );

class _Source implements MonthlyGamesSource {
  @override
  Future<Map<YearMonth, List<CountryGame>>> fetchMonths(String username, List<YearMonth> months) async => {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const week = 7 * 24;

  group('QualityTrendService', () {
    test('semaine de chaque partie, la plus récente en dernier', () {
      expect(QualityTrendService.weekOf(_game(1), _now, _weeks), _weeks - 1);
      expect(QualityTrendService.weekOf(_game(week + 1), _now, _weeks), _weeks - 2);
      expect(QualityTrendService.weekOf(_game(13 * week - 1), _now, _weeks), 0);
      expect(QualityTrendService.weekOf(_game(13 * week + 1), _now, _weeks), isNull);
    });

    test('parties réparties sur la semaine', () {
      final games = [for (var i = 0; i < 20; i++) _game(i)].reversed.toList();
      final picked = QualityTrendService.spread(games, 4);
      expect(picked.length, 4);
      expect(picked.toSet().length, 4);
      expect(picked.first, isNot(games.first));
      expect(QualityTrendService.spread(games.take(3).toList(), 10).length, 3);
    });

    test('à analyser : de quoi compléter chaque semaine, les analysées comptent', () {
      // Dernière semaine : 15 parties dont 4 analysées ; avant-dernière : 3.
      final last = [for (var i = 0; i < 15; i++) _game(i + 1)];
      final previous = [for (var i = 0; i < 3; i++) _game(week + i + 1)];
      final weeks = QualityTrendService.byWeek([...last, ...previous], _now, _weeks);
      final analysed = last.take(4).toSet();
      final plan = QualityTrendService.plan(weeks, analysed.contains);
      expect(plan.where(last.contains).length, 6);
      expect(plan.where(previous.contains).length, 3);
      expect(plan.any(analysed.contains), isFalse);
    });

    test('parties en plus : aux semaines qui en ont le moins', () {
      final a = [for (var i = 0; i < 30; i++) _game(i + 1)];
      final b = [for (var i = 0; i < 30; i++) _game(week + i + 1)];
      final weeks = QualityTrendService.byWeek([...a, ...b], _now, _weeks);
      // Semaine a : 14 analysées ; b : aucune.
      final analysed = a.take(14).toSet();
      final plan = QualityTrendService.plan(weeks, analysed.contains, extra: 6);
      // b : 10 pour compléter, puis 4 pour rattraper a ; les 2 dernières
      // alternent, la semaine la plus récente d'abord.
      expect(plan.where(b.contains).length, 15);
      expect(plan.where(a.contains).length, 1);
    });

    test('précision par semaine, pondérée par les coups', () {
      final first = _game(1), second = _game(2, opponentRating: 1600);
      final analyses = {
        first: _analysis(80, 70, moves: 10),
        second: _analysis(90, 76, moves: 30),
      };
      final weeks = QualityTrendService.weeks([first, second, _game(3)], (game) => analyses[game], _now, _weeks);
      final last = weeks.last;
      expect(last.games, 2);
      expect(last.player, closeTo(87.5, 1e-9));
      expect(last.opponent, closeTo(74.5, 1e-9));
      expect(last.opponentRating, 1550);
      expect(weeks.first.games, 0);
      expect(weeks.first.player, isNull);
    });

    List<TrendWeek> trend(double Function(int week) player, double Function(int week) opponent,
            {double Function(int week)? rating}) =>
        [
          for (var i = 0; i < _weeks; i++)
            TrendWeek(_now, 10, player(i), opponent(i), rating?.call(i) ?? 1500),
        ];

    test('conclusion : le joueur, ses adversaires et leur classement', () {
      expect(QualityTrendService.verdict(trend((_) => 80, (w) => 76 + w * 0.5)),
          (player: Trend.stable, opponents: Trend.up, rating: Trend.stable));
      expect(QualityTrendService.verdict(trend((w) => 84 - w * 0.5, (_) => 78)),
          (player: Trend.down, opponents: Trend.stable, rating: Trend.stable));
      expect(QualityTrendService.verdict(trend((w) => 78 + w * 0.5, (_) => 78)),
          (player: Trend.up, opponents: Trend.stable, rating: Trend.stable));
      // Même précision, classement en baisse : à classement égal, plus forts.
      expect(QualityTrendService.verdict(trend((_) => 80, (_) => 78, rating: (w) => 1560 - w * 10.0)),
          (player: Trend.stable, opponents: Trend.stable, rating: Trend.down));
      // Trop peu de semaines analysées.
      final few = [
        for (var i = 0; i < _weeks; i++)
          TrendWeek(_now, i < 3 ? 10 : 0, i < 3 ? 80 : null, i < 3 ? 78 : null, null),
      ];
      expect(QualityTrendService.verdict(few), isNull);
    });

    test('1 mois : 4 semaines, les 2 premières comparées aux 2 dernières', () {
      expect(QualityTrendService.weekCount(30), 4);
      expect(QualityTrendService.weekCount(90), 13);
      final month = [for (var i = 0; i < 4; i++) TrendWeek(_now, 10, 84.0 - i, 78, 1500)];
      expect(QualityTrendService.edges(month, (week) => week.player), (from: 83.5, to: 81.5));
      expect(QualityTrendService.verdict(month)?.player, Trend.down);
      expect(QualityTrendService.verdict(month.take(3).toList()), isNull);
    });
  });

  group('QualityTrendViewModel', () {
    test('analyses gardées reprises, seules les manquantes à analyser', () async {
      final games = [for (var i = 0; i < 12; i++) _game(i + 1), _game(2, timeClass: 'rapid')];
      final store = EvalStore(newDatabaseFactoryMemory());
      for (final game in games.take(3)) {
        await store.putMoveAnalysis(GameAnalysisRunner.key(game), _analysis(80, 75));
      }
      // Ancienne analyse, sans précision : refaite.
      await store.putMoveAnalysis(GameAnalysisRunner.key(games[3]), const GameMoveAnalysis(MoveQualityCounts.empty));
      final timeClass = TimeClassViewModel();
      final viewModel = QualityTrendViewModel(
        games,
        username: 'alice',
        repository: GameRepository(store: GameStore(newDatabaseFactoryMemory()), source: _Source()),
        store: store,
        now: _now,
        weekCount: _weeks,
        timeClassFilter: timeClass,
      );
      expect(viewModel.trendTimeClass, 'blitz');
      expect(viewModel.totalGames, 12);
      viewModel.load();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(viewModel.analysedGames, 3);
      expect(viewModel.reusedGames, 3);
      expect(viewModel.pending.length, 7);
      expect(viewModel.weeks.last.player, closeTo(80, 1e-9));
      // Autre cadence : ses propres parties.
      timeClass.select('rapid');
      expect(viewModel.totalGames, 1);
      expect(viewModel.pending.length, 1);
      viewModel.dispose();
    });
  });
}
