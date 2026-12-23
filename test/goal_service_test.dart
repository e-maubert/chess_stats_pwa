import 'package:chess_stats_pwa/models/blunder.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/services/blunder_stats_service.dart';
import 'package:chess_stats_pwa/services/goal_service.dart';
import 'package:chess_stats_pwa/services/player_profile_service.dart';
import 'package:flutter_test/flutter_test.dart';

List<CountryGame> _games(List<int> ratings) => [
      for (final (day, rating) in ratings.indexed)
        CountryGame(
          opponent: 'bob',
          timeClass: 'rapid',
          result: 'win',
          playerColor: 'white',
          opening: 'Ruy-Lopez',
          rating: rating,
          endTime: DateTime.utc(2026, 12, 1 + day),
        ),
    ];

/// Précision [accuracy] à l'ouverture (100 coups) et en finale (300 coups).
ProfileScores _scores(double opening, double endgame, {int blunders = 0}) => ProfileScores(
      {ProfileAxis.opening: opening, ProfileAxis.middlegame: null, ProfileAxis.endgame: endgame},
      const {ProfileAxis.opening: 100, ProfileAxis.middlegame: 10, ProfileAxis.endgame: 300},
      blunders: blunders,
      playedMoves: 400,
    );

void main() {
  group('Palier', () {
    test('en progression : la centaine suivante', () {
      final goal = GoalService.goal(_games([955, 960, 965, 970, 975, 980, 990, 1000, 1010, 1020]).reversed)!;
      expect((goal.current, goal.change, goal.target, goal.regain), (1020, 65, 1100, false));
      expect(goal.winsNeeded, 10);
      expect(goal.close, isFalse);
    });

    test('pile sur une centaine : la suivante', () {
      expect(GoalService.goal(_games(List.filled(10, 1000)))!.target, 1100);
    });

    test('en nette baisse : le meilleur classement de la période', () {
      final goal = GoalService.goal(_games([1000, 1030, 1020, 1010, 1000, 990, 980, 975, 970, 960]))!;
      expect((goal.target, goal.regain), (1030, true));
    });

    test('aux portes du palier : 50 points ou moins', () {
      expect(GoalService.goal(_games(List.filled(10, 1050)))!.close, isTrue);
      expect(GoalService.goal(_games(List.filled(10, 1049)))!.close, isFalse);
    });

    test('trop peu de parties : pas d\'objectif', () {
      expect(GoalService.goal(_games(List.filled(9, 1000))), isNull);
    });
  });

  test('joueurs plus forts : 200 points au-dessus, à la centaine', () {
    expect(GoalService.higherRating(1020), 1200);
    expect(GoalService.higherRating(575), 800);
  });

  group('Précision', () {
    test('moyenne pondérée par les coups, phases non notées ignorées', () {
      expect(GoalService.accuracy(_scores(80, 90)), closeTo(87.5, 1e-9));
    });

    test('comparable jusqu\'à 1 point en dessous, sinon rien', () {
      expect(GoalService.similar(_scores(87, 87), _scores(88, 88)), isNotNull);
      expect(GoalService.similar(_scores(90, 90), _scores(88, 88)), isNotNull);
      expect(GoalService.similar(_scores(86, 86), _scores(88, 88)), isNull);
      expect(GoalService.similar(_scores(87, 87), null), isNull);
    });
  });

  test('problèmes : le motif de gaffe le plus fréquent, s\'il revient 3 fois', () {
    BlunderStats stats(int forks) => BlunderStats(30, [
          for (var i = 0; i < forks; i++)
            (
              game: _games([1000]).single,
              blunder: const Blunder(
                fen: 'f',
                ply: 20,
                uci: 'e2e4',
                cost: BlunderCost.other,
                motif: BlunderMotif.fork,
                phase: GamePhase.middlegame,
              ),
            ),
        ]);
    expect(GoalService.puzzleTheme(stats(3)), BlunderMotif.fork);
    expect(GoalService.puzzleTheme(stats(2)), isNull);
  });

  test('gaffes : 20 % de moins, seulement s\'il y en a assez', () {
    final goal = GoalService.blunders(_scores(80, 80, blunders: 20))!;
    expect(goal.current, closeTo(5, 1e-9));
    expect(goal.target, closeTo(4, 1e-9));
    expect(GoalService.blunders(_scores(80, 80, blunders: 4)), isNull);
  });
}
