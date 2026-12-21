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

  /// Coups de ce camp.
  final int moves;

  /// Gaffes de ce camp : coups qui perdent au moins
  /// [PlayerProfileService.blunderLoss] points de chances de gain, hors
  /// occasions manquées (comme la carte « Qualité des coups »).
  final int blunders;

  const SideMoments({
    this.winning = false,
    this.converted = false,
    this.losing = false,
    this.saved = false,
    this.chances = 0,
    this.taken = 0,
    this.moves = 0,
    this.blunders = 0,
  });
}

/// Notes sur 100 d'un camp ; null = pas assez de coups pour noter.
class ProfileScores {
  final Map<ProfileAxis, double?> scores;

  /// Coups notés par branche (pour la branche Temps : coups sous pression).
  final Map<ProfileAxis, int> moves;

  /// Gaffes et coups joués (branche Gaffes), sur les parties notées.
  final int blunders;
  final int playedMoves;

  const ProfileScores(this.scores, this.moves, {this.blunders = 0, this.playedMoves = 0});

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
/// punies par une réponse qui perd moins de [punishLoss] points ; gaffes
/// = note tirée du taux de gaffes par coup ([blunderScore]).
class PlayerProfileService {
  /// Version du calcul des composantes d'un camp ([gameAccuracy],
  /// [moments]), gardées dans la table partagée `game_scores` : à
  /// incrémenter quand ce calcul change (seuils, formule de précision…),
  /// pour ne pas mélanger d'anciennes composantes avec les nouvelles.
  static const int statsVersion = 1;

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
  static const double blunderLoss = MoveClassificationService.mistakeLoss;

  /// Taux de gaffes (pour 100 coups) qui vaut une note de 50 ; chaque
  /// division du taux par deux rapporte [blunderHalvingPoints] points.
  /// Calé sur des parties réelles (décembre 2026) : environ 7 gaffes pour
  /// 100 coups vers 550 Elo, 4,5 vers 1000, 3 vers 1500 (et 2300 en
  /// bullet), 1 à 1,3 au niveau GM : la plupart des joueurs entre 50 et 100.
  static const double blunderRateAt50 = 6;
  static const double blunderHalvingPoints = 20;

  /// Note (0 à 100) pour [blunders] gaffes en [moves] coups : 6 pour 100
  /// coups vaut 50, 3 vaut 70, 1,5 vaut 90, 12 vaut 30 (échelle
  /// logarithmique).
  static double blunderScore(int blunders, int moves) {
    if (blunders == 0) return 100;
    final rate = 100 * blunders / moves;
    return (50 - blunderHalvingPoints * math.log(rate / blunderRateAt50) / math.ln2).clamp(0, 100).toDouble();
  }

  /// Notes sur lesquelles tombent les cercles du diagramme (puis le bord, 100).
  static const List<int> chartTicks = [50, 75];

  /// Position sur le diagramme (0 au centre, 100 au bord) d'une note
  /// [score], la même échelle pour toutes les branches : chaque tiers du
  /// rayon couvre 0–50, 50–75 puis 75–100 (les cercles tombent sur 50 et
  /// 75), pour mieux séparer les notes élevées, les plus fréquentes.
  static double chartValue(double score) {
    final value = score.clamp(0, 100).toDouble();
    if (value <= 50) return value * 2 / 3;
    if (value <= 75) return 100 / 3 + (value - 50) * 4 / 3;
    return 200 / 3 + (value - 75) * 4 / 3;
  }

  /// Positions sur le diagramme (voir [chartValue]) des notes [scores], une
  /// par branche dans l'ordre. Une note manquante (null) n'est pas tracée à
  /// 0 : son point est posé sur le segment qui relie les branches notées
  /// voisines, pour que le tracé passe de l'une à l'autre sans plonger vers
  /// le centre. Si ces voisines sont à un demi-tour ou plus l'une de
  /// l'autre (peu de branches notées), le tracé passe par le centre.
  static List<double> chartPolygon(List<double?> scores) {
    final count = scores.length;
    final values = [for (final score in scores) score == null ? null : chartValue(score)];
    if (values.every((value) => value == null)) return List.filled(count, 0);
    final step = 2 * math.pi / count;
    double between(int index) {
      var before = 1, after = 1;
      while (values[(index - before) % count] == null) {
        before++;
      }
      while (values[(index + after) % count] == null) {
        after++;
      }
      final from = values[(index - before) % count]!;
      final to = values[(index + after) % count]!;
      final span = (before + after) * step;
      // Voisins à un demi-tour ou plus : pas de segment entre eux qui croise
      // cette branche, le tracé passe par le centre (sans point dessiné).
      if (span >= math.pi - 1e-9) return 0;
      final angle = before * step;
      final divisor = from * math.sin(angle) + to * math.sin(span - angle);
      return divisor == 0 ? 0 : from * to * math.sin(span) / divisor;
    }

    return [for (var i = 0; i < count; i++) values[i] ?? between(i)];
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
    var moves = 0, blunders = 0;
    // Coups de ce camp : de la position i à i + 1, i pair pour les blancs.
    for (var i = white ? 0 : 1; i + 1 < wins.length; i += 2) {
      moves++;
      if (wins[i] - wins[i + 1] < blunderLoss) continue;
      // Occasion manquée (voir MoveClassificationService.classify) :
      // l'adversaire venait de faire une erreur et le coup n'en rend que
      // le bénéfice.
      final missed = i > 0 &&
          wins[i] - wins[i - 1] >= MoveClassificationService.opponentErrorLoss &&
          wins[i + 1] >= wins[i - 1] - MoveClassificationService.missLoss;
      if (!missed) blunders++;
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
      moves: moves,
      blunders: blunders,
    );
  }

  /// Médiane (arrondie) des classements [ratings], les inconnus (null)
  /// ignorés : niveau d'un joueur, qui résiste aux pointes et aux chutes de
  /// forme ; null sans classement.
  static int? medianRating(Iterable<int?> ratings) {
    final sorted = ratings.nonNulls.toList()..sort();
    if (sorted.isEmpty) return null;
    final middle = sorted.length ~/ 2;
    return sorted.length.isOdd ? sorted[middle] : ((sorted[middle - 1] + sorted[middle]) / 2).round();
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
  static ProfileScores scores(List<SideAccuracy> sides, [List<SideMoments> moments = const []]) =>
      scoresOf(ProfileTotals.of(sides, moments));

  /// Notes tirées des composantes additionnées [totals] (d'un joueur, ou de
  /// plusieurs : joueurs du même niveau).
  static ProfileScores scoresOf(ProfileTotals totals) {
    final result = <ProfileAxis, double?>{};
    final moves = <ProfileAxis, int>{};
    for (final phase in GamePhase.values) {
      final axis = ProfileAxis.values[phase.index];
      final count = totals.counts[phase.index];
      moves[axis] = count;
      result[axis] = count >= minPhaseMoves ? totals.sums[phase.index] / count : null;
    }
    final pressureCount = totals.pressureCount;
    moves[ProfileAxis.time] = pressureCount;
    if (totals.timedGames < minClockGames) {
      result[ProfileAxis.time] = null;
    } else {
      final calm = 100 * (totals.timedGames - totals.pressuredGames) / totals.timedGames;
      result[ProfileAxis.time] =
          pressureCount >= minPressureMoves ? (calm + totals.pressureSum / pressureCount) / 2 : calm;
    }
    moves[ProfileAxis.conversion] = totals.winning;
    moves[ProfileAxis.defense] = totals.losing;
    moves[ProfileAxis.tactics] = totals.chances;
    moves[ProfileAxis.blunderFree] = totals.moves;
    result[ProfileAxis.conversion] = _share(totals.converted, totals.winning, minMomentGames);
    result[ProfileAxis.defense] = _share(totals.saved, totals.losing, minMomentGames);
    result[ProfileAxis.tactics] = _share(totals.taken, totals.chances, minChances);
    result[ProfileAxis.blunderFree] = totals.momentGames < minMomentGames || totals.moves == 0
        ? null
        : blunderScore(totals.blunders, totals.moves);
    return ProfileScores(result, moves, blunders: totals.blunders, playedMoves: totals.moves);
  }
}

/// Composantes du profil additionnées sur plusieurs parties (d'un camp, ou
/// de plusieurs joueurs) : tout ce qu'il faut pour les notes
/// ([PlayerProfileService.scoresOf]).
class ProfileTotals {
  /// Précisions des coups additionnées et coups notés, par phase.
  final List<double> sums;
  final List<int> counts;

  /// Idem pour les coups joués sous pression du temps.
  final double pressureSum;
  final int pressureCount;

  /// Parties avec pendule, et parmi elles celles passées sous le seuil de
  /// pression du temps.
  final int timedGames;
  final int pressuredGames;

  /// Parties avec moments décisifs (évaluations connues).
  final int momentGames;
  final int winning, converted, losing, saved, chances, taken, moves, blunders;

  const ProfileTotals({
    required this.sums,
    required this.counts,
    this.pressureSum = 0,
    this.pressureCount = 0,
    this.timedGames = 0,
    this.pressuredGames = 0,
    this.momentGames = 0,
    this.winning = 0,
    this.converted = 0,
    this.losing = 0,
    this.saved = 0,
    this.chances = 0,
    this.taken = 0,
    this.moves = 0,
    this.blunders = 0,
  });

  /// Somme des parties [sides] et des moments décisifs [moments].
  factory ProfileTotals.of(List<SideAccuracy> sides, [List<SideMoments> moments = const []]) {
    final sums = List.filled(GamePhase.values.length, 0.0);
    final counts = List.filled(GamePhase.values.length, 0);
    var pressureSum = 0.0;
    var pressureCount = 0, timed = 0, pressured = 0;
    for (final side in sides) {
      for (var phase = 0; phase < sums.length; phase++) {
        sums[phase] += side.sums[phase];
        counts[phase] += side.counts[phase];
      }
      if (!side.hasClock) continue;
      timed++;
      if (side.pressured) pressured++;
      pressureSum += side.pressureSum;
      pressureCount += side.pressureCount;
    }
    int count(bool Function(SideMoments game) test) => moments.where(test).length;
    int sum(int Function(SideMoments game) value) => moments.fold(0, (total, game) => total + value(game));
    return ProfileTotals(
      sums: sums,
      counts: counts,
      pressureSum: pressureSum,
      pressureCount: pressureCount,
      timedGames: timed,
      pressuredGames: pressured,
      momentGames: moments.length,
      winning: count((game) => game.winning),
      converted: count((game) => game.converted),
      losing: count((game) => game.losing),
      saved: count((game) => game.saved),
      chances: sum((game) => game.chances),
      taken: sum((game) => game.taken),
      moves: sum((game) => game.moves),
      blunders: sum((game) => game.blunders),
    );
  }
}
