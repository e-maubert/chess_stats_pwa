import 'dart:math' as math;

import '../models/blunder.dart' show BlunderMotif;
import '../models/country_game.dart';
import 'blunder_stats_service.dart';
import 'player_profile_service.dart';

/// Objectif de classement du joueur dans une cadence (bloc « Ton objectif »
/// de la carte « Tes priorités »).
class RatingGoal {
  /// Classement actuel, et au début de la période.
  final int current;
  final int start;

  /// Classement à atteindre : la centaine suivante, ou le meilleur de la
  /// période si le joueur a nettement baissé ([regain]).
  final int target;
  final bool regain;

  const RatingGoal({required this.current, required this.start, required this.target, this.regain = false});

  int get change => current - start;

  /// Palier tout proche ([GoalService.closeGap]).
  bool get close => target - current <= GoalService.closeGap;

  /// Victoires de plus que de défaites pour l'atteindre, environ.
  int get winsNeeded => math.max(1, ((target - current) / GoalService.pointsPerWin).ceil());
}

class GoalService {
  /// Parties classées minimum pour fixer un objectif.
  static const int minGames = 10;

  /// Variation du classement à partir de laquelle le joueur progresse ou
  /// baisse nettement.
  static const int notableChange = 30;

  /// Points manquants jusqu'auxquels le joueur est « aux portes » du palier.
  static const int closeGap = 50;

  /// Points gagnés environ par victoire contre un joueur de même force.
  static const int pointsPerWin = 8;

  /// Écart entre le classement du joueur et celui des joueurs plus forts
  /// auxquels on compare sa précision, et largeur (±) de leur niveau.
  static const int higherStep = 200;
  static const int higherWidth = 100;

  /// Points de précision en dessous des joueurs plus forts jusqu'auxquels
  /// elle reste comparable.
  static const double similarAccuracy = 1;

  /// Baisse visée du taux de gaffes, et gaffes minimum pour la proposer.
  static const double blunderCut = 0.2;
  static const int minBlunders = 5;

  /// Gaffes d'un même type minimum pour cibler les problèmes à faire.
  static const int minMotifBlunders = 3;

  /// Objectif d'après [games] (parties d'une même cadence sur la période) ;
  /// null avec trop peu de parties classées.
  static RatingGoal? goal(Iterable<CountryGame> games) {
    final rated = [
      for (final game in games)
        if (game.rated && game.rating != null && game.endTime != null) game
    ]..sort((a, b) => a.endTime!.compareTo(b.endTime!));
    if (rated.length < minGames) return null;
    final start = rated.first.rating!, current = rated.last.rating!;
    final best = rated.map((g) => g.rating!).reduce(math.max);
    final regain = current - start <= -notableChange;
    return RatingGoal(
      current: current,
      start: start,
      target: regain ? best : (current ~/ 100 + 1) * 100,
      regain: regain,
    );
  }

  /// Niveau (arrondi à la centaine) des joueurs plus forts à comparer.
  static int higherRating(int current) => ((current + higherStep) / 100).round() * 100;

  /// Précision moyenne de tous les coups notés, toutes phases confondues ;
  /// null si aucune phase n'est notée.
  static double? accuracy(ProfileScores scores) {
    var sum = 0.0;
    var moves = 0;
    for (final axis in const [ProfileAxis.opening, ProfileAxis.middlegame, ProfileAxis.endgame]) {
      final score = scores[axis];
      if (score == null) continue;
      final count = scores.moves[axis] ?? 0;
      sum += score * count;
      moves += count;
    }
    return moves == 0 ? null : sum / moves;
  }

  /// Précisions du joueur et des joueurs plus forts si la sienne est au
  /// niveau de la leur ; null sinon : on ne le dit que si c'est vrai.
  static ({double mine, double theirs})? similar(ProfileScores player, ProfileScores? higher) {
    if (higher == null) return null;
    final mine = accuracy(player), theirs = accuracy(higher);
    if (mine == null || theirs == null || mine < theirs - similarAccuracy) return null;
    return (mine: mine, theirs: theirs);
  }

  /// Type de problèmes de tactique à travailler en priorité : le motif de
  /// gaffe le plus fréquent du joueur ; null si aucun ne revient assez.
  static BlunderMotif? puzzleTheme(BlunderStats stats) {
    final group = stats.byMotif.firstOrNull;
    return group == null || group.$2.length < minMotifBlunders ? null : group.$1;
  }

  /// Gaffes pour 100 coups du joueur, et taux à viser ; null s'il en fait
  /// trop peu.
  static ({double current, double target})? blunders(ProfileScores player) {
    if (player.blunders < minBlunders || player.playedMoves == 0) return null;
    final rate = 100 * player.blunders / player.playedMoves;
    return (current: rate, target: rate * (1 - blunderCut));
  }
}
