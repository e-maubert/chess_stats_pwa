import 'dart:math' as math;

import '../models/accuracy_profile.dart';
import '../models/blunder.dart';
import 'blunder_service.dart';
import 'blunder_stats_service.dart';
import 'game_phase_service.dart';
import 'move_classification_service.dart';

/// Branches du profil du joueur (diagramme en araignée), dans l'ordre
/// d'affichage.
enum ProfileAxis { opening, middlegame, endgame, time }

/// Notes sur 100 d'un camp ; null = pas assez de coups pour noter.
class ProfileScores {
  final Map<ProfileAxis, double?> scores;

  /// Coups notés par branche (pour la branche Temps : coups sous pression).
  final Map<ProfileAxis, int> moves;

  const ProfileScores(this.scores, this.moves);

  double? operator [](ProfileAxis axis) => scores[axis];
}

/// Profil du joueur et, pour comparer, de ses adversaires (tous confondus)
/// sur les mêmes parties.
class PlayerProfile {
  /// Parties prises en compte.
  final int games;
  final ProfileScores player;
  final ProfileScores opponents;

  const PlayerProfile(this.games, this.player, this.opponents);

  /// Écart (en points) entre le joueur et ses adversaires sur [axis] ; null
  /// si l'un des deux n'est pas noté.
  double? gap(ProfileAxis axis) {
    final mine = player[axis];
    final theirs = opponents[axis];
    return mine == null || theirs == null ? null : mine - theirs;
  }

  /// Écart minimum (en points) pour parler de point fort ou faible : en
  /// dessous, la différence avec les adversaires n'est pas significative.
  static const double minGap = 2;

  List<ProfileAxis> get _byGap => [
        for (final axis in ProfileAxis.values)
          if (gap(axis) != null) axis
      ]..sort((a, b) => gap(b)!.compareTo(gap(a)!));

  /// Branche où le joueur devance le plus ses adversaires, d'au moins
  /// [minGap] points ; null sinon.
  ProfileAxis? get strongest {
    final axes = _byGap;
    return axes.isNotEmpty && gap(axes.first)! >= minGap ? axes.first : null;
  }

  /// Branche où le joueur est le plus en retard sur ses adversaires, d'au
  /// moins [minGap] points ; null sinon.
  ProfileAxis? get weakest {
    final axes = _byGap;
    return axes.isNotEmpty && gap(axes.last)! <= -minGap ? axes.last : null;
  }
}

/// Calcul du profil du joueur : une note sur 100 par phase de jeu
/// (ouverture, milieu de jeu, finale) et pour la gestion du temps.
///
/// Précision d'un coup (formule de Lichess) : à partir de la perte de
/// chances de gain causée par le coup (0 à 100 points),
/// `103,17 × e^(−0,0435 × perte) − 3,17`, bornée entre 0 et 100. Un coup
/// parfait vaut 100, une perte de 10 points de chances de gain environ 64,
/// une perte de 30 points environ 25. Note d'une phase = moyenne des
/// précisions des coups joués dans cette phase (les coups forcés, seul coup
/// légal, ne comptent pas).
///
/// Gestion du temps : moyenne de deux notes, la part des parties terminées
/// sans passer sous 10 % du temps de départ, et la précision des coups
/// joués sous ce seuil (si au moins [minPressureMoves] coups).
class PlayerProfileService {
  /// Coups minimum dans une phase pour la noter.
  static const int minPhaseMoves = 15;

  /// Coups minimum sous pression du temps pour noter leur précision.
  static const int minPressureMoves = 5;

  /// Parties avec pendule minimum pour noter la gestion du temps.
  static const int minClockGames = 5;

  /// Précision (0 à 100) d'un coup qui fait perdre [loss] points de chances
  /// de gain.
  static double moveAccuracy(double loss) =>
      (103.1668 * math.exp(-0.04354 * math.max(0, loss)) - 3.1669).clamp(0, 100).toDouble();

  /// Précision des coups des deux camps d'une partie ([positions] : une
  /// évaluation par position de [replay]). [white] : couleur du joueur ;
  /// [baseTime] : temps de départ en secondes (null = inconnu).
  static GameAccuracy gameAccuracy(
    GameReplay replay,
    List<PositionAnalysis> positions,
    GamePhases? phases, {
    required bool white,
    int? baseTime,
  }) {
    final threshold = baseTime == null
        ? BlunderStatsService.defaultTimePressure
        : baseTime * BlunderStatsService.timePressureShare;
    final sums = [List.filled(3, 0.0), List.filled(3, 0.0)];
    final counts = [List.filled(3, 0), List.filled(3, 0)];
    final pressureSums = [0.0, 0.0];
    final pressureCounts = [0, 0];
    final clocks = [false, false];
    for (var ply = 0; ply < replay.moves.length && ply + 1 < positions.length; ply++) {
      if (replay.moves[ply].legalMoves <= 1) continue;
      final whiteMove = ply.isEven;
      // 0 = joueur, 1 = adversaire.
      final side = whiteMove == white ? 0 : 1;
      final sign = whiteMove ? 1 : -1;
      final loss = MoveClassificationService.winPercent(sign * positions[ply].cp) -
          MoveClassificationService.winPercent(sign * positions[ply + 1].cp);
      final accuracy = moveAccuracy(loss);
      final phase = BlunderService.phaseAt(ply, phases).index;
      sums[side][phase] += accuracy;
      counts[side][phase]++;
      final clock = BlunderService.clockBefore(ply, phases);
      if (clock == null) continue;
      clocks[side] = true;
      if (clock < threshold) {
        pressureSums[side] += accuracy;
        pressureCounts[side]++;
      }
    }
    SideAccuracy of(int side) => SideAccuracy(
          sums: sums[side],
          counts: counts[side],
          pressureSum: pressureSums[side],
          pressureCount: pressureCounts[side],
          hasClock: clocks[side],
        );
    return GameAccuracy(of(0), of(1));
  }

  /// Profil du joueur et de ses adversaires sur les parties [games].
  static PlayerProfile profile(Iterable<GameAccuracy> games) {
    final list = games.toList();
    return PlayerProfile(
      list.length,
      scores([for (final game in list) game.player]),
      scores([for (final game in list) game.opponent]),
    );
  }

  /// Notes d'un camp sur plusieurs parties.
  static ProfileScores scores(List<SideAccuracy> sides) {
    final result = <ProfileAxis, double?>{};
    final moves = <ProfileAxis, int>{};
    for (final phase in GamePhase.values) {
      final axis = ProfileAxis.values[phase.index];
      var sum = 0.0, count = 0;
      for (final side in sides) {
        sum += side.sums[phase.index];
        count += side.counts[phase.index];
      }
      moves[axis] = count;
      result[axis] = count >= minPhaseMoves ? sum / count : null;
    }
    final timed = sides.where((side) => side.hasClock).toList();
    var pressureSum = 0.0, pressureCount = 0;
    for (final side in timed) {
      pressureSum += side.pressureSum;
      pressureCount += side.pressureCount;
    }
    moves[ProfileAxis.time] = pressureCount;
    if (timed.length < minClockGames) {
      result[ProfileAxis.time] = null;
    } else {
      final calm = 100 * timed.where((side) => !side.pressured).length / timed.length;
      result[ProfileAxis.time] =
          pressureCount >= minPressureMoves ? (calm + pressureSum / pressureCount) / 2 : calm;
    }
    return ProfileScores(result, moves);
  }
}
