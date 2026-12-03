import 'dart:math' as math;

import '../models/accuracy_profile.dart';
import '../models/blunder.dart';
import 'blunder_service.dart';
import 'blunder_stats_service.dart';
import 'game_phase_service.dart';
import 'move_classification_service.dart';

/// Branches du profil du joueur (diagramme en araignée), dans l'ordre
/// d'affichage : les trois phases (précision des coups), puis les moments
/// décisifs.
enum ProfileAxis { opening, middlegame, endgame, conversion, defense, tactics, blunderFree, time }

/// Une partie du profil : précision et évaluations, et résultat du point de
/// vue du joueur ('win', 'loss' ou 'draw').
typedef ProfileGame = ({GameAccuracy accuracy, String result});

/// Moments décisifs d'un camp dans une partie.
class SideMoments {
  /// A eu au moins [PlayerProfileService.winningShare] % de chances de gain.
  final bool winning;

  /// [winning] et a gagné la partie.
  final bool converted;

  /// Est tombé à [PlayerProfileService.losingShare] % de chances de gain ou
  /// moins.
  final bool losing;

  /// [losing] et n'a pas perdu la partie.
  final bool saved;

  /// Erreurs de l'adversaire (au moins [PlayerProfileService.errorLoss]
  /// points de chances de gain) suivies d'un coup de ce camp.
  final int chances;

  /// [chances] punies : la réponse perd moins de
  /// [PlayerProfileService.punishLoss] points.
  final int taken;

  /// Au moins une gaffe : un coup de ce camp qui perd au moins
  /// [PlayerProfileService.blunderLoss] points de chances de gain.
  final bool blundered;

  const SideMoments({
    this.winning = false,
    this.converted = false,
    this.losing = false,
    this.saved = false,
    this.chances = 0,
    this.taken = 0,
    this.blundered = false,
  });
}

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
///
/// Moments décisifs (d'après l'évaluation de chaque position) : conversion
/// = part des parties gagnées parmi celles où le camp a eu au moins
/// [winningShare] % de chances de gain ; défense = part des parties non
/// perdues parmi celles où il est tombé à [losingShare] % ou moins ;
/// tactique = part des erreurs de l'adversaire (au moins [errorLoss] points)
/// punies par une réponse qui perd moins de [punishLoss] points ; sans
/// gaffe = part des parties sans aucun coup qui perde au moins
/// [blunderLoss] points.
class PlayerProfileService {
  /// Coups minimum dans une phase pour la noter.
  static const int minPhaseMoves = 15;

  /// Coups minimum sous pression du temps pour noter leur précision.
  static const int minPressureMoves = 5;

  /// Parties avec pendule minimum pour noter la gestion du temps.
  static const int minClockGames = 5;

  /// Chances de gain (%) à partir desquelles une position est gagnante
  /// (environ +3,8 pions).
  static const double winningShare = 80;

  /// Chances de gain (%) en dessous desquelles une position est perdante
  /// (environ −3,8 pions).
  static const double losingShare = 20;

  /// Perte (points de chances de gain) qui fait d'un coup de l'adversaire
  /// une erreur à punir.
  static const double errorLoss = 10;

  /// Perte maximale (points) de la réponse pour que l'erreur soit punie.
  static const double punishLoss = 5;

  /// Parties minimum (positions gagnantes, ou perdantes) pour noter la
  /// conversion (ou la défense).
  static const int minMomentGames = 5;

  /// Erreurs de l'adversaire minimum pour noter la tactique.
  static const int minChances = 10;

  /// Perte (points de chances de gain) qui fait d'un coup une gaffe.
  static const double blunderLoss = 20;

  /// Part d'erreurs (100 − précision) au bord (100) et au centre (0) du
  /// diagramme, pour les branches de précision.
  static const double chartBestError = 1;
  static const double chartWorstError = 50;

  /// Position sur le diagramme (0 au centre, 100 au bord) de la note [score]
  /// de [axis]. Précision des phases : échelle logarithmique de la part
  /// d'erreurs (100 − note), deux fois moins d'erreurs valant toujours le
  /// même pas (90 → 95 autant que 80 → 90). Autres branches : chaque tiers
  /// du rayon couvre 0–50, 50–75 et 75–100 (les cercles du diagramme
  /// tombent sur 50 et 75), les notes étant le plus souvent au-dessus de 50.
  static double chartValue(ProfileAxis axis, double score) {
    if (axis.index > ProfileAxis.endgame.index) {
      final value = score.clamp(0, 100).toDouble();
      return value <= 50 ? value * 2 / 3 : 100 / 3 + (value - 50) * 4 / 3;
    }
    final error = (100 - score).clamp(chartBestError, chartWorstError);
    return 100 * math.log(chartWorstError / error) / math.log(chartWorstError / chartBestError);
  }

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
    return GameAccuracy(
      of(0),
      of(1),
      white: white,
      evals: [for (final position in positions) position.cp],
    );
  }

  /// Moments décisifs du camp [white] d'après [evals] (centipions, point de
  /// vue des blancs, une par position) ; [result] : son résultat ('win',
  /// 'loss' ou 'draw').
  static SideMoments moments(List<int> evals, {required bool white, required String result}) {
    if (evals.isEmpty) return const SideMoments();
    final sign = white ? 1 : -1;
    final wins = [for (final cp in evals) MoveClassificationService.winPercent(sign * cp)];
    final winning = wins.any((win) => win >= winningShare);
    final losing = wins.any((win) => win <= losingShare);
    var chances = 0, taken = 0;
    var blundered = false;
    // Coups de ce camp : de la position i à i + 1, i pair pour les blancs.
    for (var i = white ? 0 : 1; i + 1 < wins.length; i += 2) {
      if (wins[i] - wins[i + 1] >= blunderLoss) {
        blundered = true;
        break;
      }
    }
    // Position i : au trait les blancs si i est pair. Coup de l'adversaire
    // de i à i + 1, réponse de ce camp de i + 1 à i + 2.
    for (var i = white ? 1 : 0; i + 2 < wins.length; i += 2) {
      if (wins[i + 1] - wins[i] < errorLoss) continue;
      chances++;
      if (wins[i + 1] - wins[i + 2] < punishLoss) taken++;
    }
    return SideMoments(
      winning: winning,
      converted: winning && result == 'win',
      losing: losing,
      saved: losing && result != 'loss',
      chances: chances,
      taken: taken,
      blundered: blundered,
    );
  }

  /// Résultat de l'adversaire quand le joueur obtient [result].
  static String opponentResult(String result) => switch (result) {
        'win' => 'loss',
        'loss' => 'win',
        _ => result,
      };

  /// Profil du joueur et de ses adversaires sur les parties [games] ; les
  /// moments décisifs ne comptent que les parties avec leurs évaluations.
  static PlayerProfile profile(Iterable<ProfileGame> games) {
    final list = games.toList();
    final complete = [
      for (final game in list)
        if (game.accuracy.complete) game
    ];
    return PlayerProfile(
      list.length,
      scores(
        [for (final game in list) game.accuracy.player],
        [
          for (final game in complete)
            moments(game.accuracy.evals!, white: game.accuracy.white!, result: game.result)
        ],
      ),
      scores(
        [for (final game in list) game.accuracy.opponent],
        [
          for (final game in complete)
            moments(game.accuracy.evals!, white: !game.accuracy.white!, result: opponentResult(game.result))
        ],
      ),
    );
  }

  /// Part (sur 100) de [count] parmi [total] ; null si [total] < [minimum].
  static double? _share(int count, int total, int minimum) => total < minimum ? null : 100 * count / total;

  /// Notes d'un camp sur plusieurs parties.
  static ProfileScores scores(List<SideAccuracy> sides, [List<SideMoments> moments = const []]) {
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
    final winning = moments.where((game) => game.winning).length;
    final losing = moments.where((game) => game.losing).length;
    final chances = moments.fold(0, (sum, game) => sum + game.chances);
    moves[ProfileAxis.conversion] = winning;
    moves[ProfileAxis.defense] = losing;
    moves[ProfileAxis.tactics] = chances;
    moves[ProfileAxis.blunderFree] = moments.length;
    result[ProfileAxis.conversion] =
        _share(moments.where((game) => game.converted).length, winning, minMomentGames);
    result[ProfileAxis.defense] = _share(moments.where((game) => game.saved).length, losing, minMomentGames);
    result[ProfileAxis.tactics] = _share(moments.fold(0, (sum, game) => sum + game.taken), chances, minChances);
    result[ProfileAxis.blunderFree] =
        _share(moments.where((game) => !game.blundered).length, moments.length, minMomentGames);
    return ProfileScores(result, moves);
  }
}
