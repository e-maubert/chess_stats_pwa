import '../models/accuracy_profile.dart';
import '../models/blunder.dart';
import '../models/country_game.dart';

/// Une semaine de la carte « Évolution de ta qualité de jeu » : précision
/// du joueur et de ses adversaires (coup par coup, toutes parties
/// analysées de la semaine confondues) et classement moyen des adversaires.
class TrendWeek {
  /// Début de la semaine (7 jours glissants).
  final DateTime start;

  /// Parties analysées de la semaine.
  final int games;

  /// Précision (0 à 100) ; null sans partie analysée.
  final double? player;
  final double? opponent;

  /// Classement moyen des adversaires de ces parties ; null si inconnu.
  final double? opponentRating;

  const TrendWeek(this.start, this.games, this.player, this.opponent, this.opponentRating);
}

/// Ce que montre l'évolution, du début à la fin de la période.
enum TrendVerdict {
  /// Pas assez de semaines analysées pour conclure.
  unknown,

  /// Rien ne bouge nettement.
  stable,

  /// Le joueur joue moins bien, ses adversaires pas mieux.
  playerDown,

  /// Ses adversaires jouent mieux, lui pas moins bien.
  opponentsUp,

  /// Les deux : le joueur baisse et ses adversaires montent.
  both,

  /// Le joueur joue mieux.
  playerUp,

  /// Ses adversaires jouent moins bien, lui pas mieux.
  opponentsDown,
}

/// Évolution de la précision du joueur et de ses adversaires, semaine par
/// semaine, sur la période choisie. Au moins [perWeek] parties par semaine
/// si possible, choisies réparties sur la semaine ; les parties déjà
/// analysées (par une autre carte ou visite) comptent toujours.
class QualityTrendService {
  /// Nombre de semaines d'une période de [days] jours : 4 pour 1 mois
  /// (30 jours), 13 pour 3 mois (90 jours).
  static int weekCount(int days) => (days / 7).round();

  /// Parties visées par semaine.
  static const int perWeek = 10;

  /// Semaines comparées au début et à la fin de la période, au plus : la
  /// moitié des semaines analysées sinon (2 sur 1 mois).
  static const int edgeWeeks = 4;

  /// Semaines analysées nécessaires pour conclure.
  static const int minWeeks = 4;

  /// Écart de précision (points) jugé net entre le début et la fin.
  static const double threshold = 1.5;

  /// Écart de classement moyen des adversaires jugé net.
  static const double ratingThreshold = 25;

  /// Somme des précisions et nombre de coups notés d'un camp, toutes
  /// phases confondues.
  static ({double sum, int count}) _side(SideAccuracy side) =>
      (sum: side.sums.fold(0.0, (a, b) => a + b), count: side.counts.fold(0, (a, b) => a + b));

  /// Semaine (0 = la plus ancienne) de [game] terminée avant [now] ; null
  /// hors des [count] dernières semaines.
  static int? weekOf(CountryGame game, DateTime now, int count) {
    final end = game.endTime;
    if (end == null || end.isAfter(now)) return null;
    final back = now.difference(end).inMinutes ~/ (7 * 24 * 60);
    return back >= count ? null : count - 1 - back;
  }

  /// Début de la semaine [index] (0 = la plus ancienne) sur [count].
  static DateTime weekStart(int index, DateTime now, int count) =>
      now.subtract(Duration(days: 7 * (count - index)));

  /// [games] répartis sur [count] semaines (de la plus ancienne à la plus
  /// récente), chaque semaine de la plus ancienne partie à la plus récente.
  static List<List<CountryGame>> byWeek(Iterable<CountryGame> games, DateTime now, int count) {
    final weeks = List.generate(count, (_) => <CountryGame>[]);
    for (final game in games) {
      final week = weekOf(game, now, count);
      if (week != null) weeks[week].add(game);
    }
    for (final week in weeks) {
      week.sort((a, b) => a.endTime!.compareTo(b.endTime!));
    }
    return weeks;
  }

  /// Jusqu'à [count] parties de [games] (triées) réparties à intervalles
  /// réguliers.
  static List<CountryGame> spread(List<CountryGame> games, int count) {
    if (count >= games.length) return List.of(games);
    if (count <= 0) return const [];
    return [for (var i = 0; i < count; i++) games[((i + 0.5) * games.length / count).floor()]];
  }

  /// Parties à analyser : de quoi compléter chaque semaine de [weeks] à
  /// [perWeek] parties ([analysed] : déjà analysées, elles comptent), puis
  /// [extra] parties de plus, données une à une aux semaines qui en ont le
  /// moins. Dans une semaine, les parties sont réparties sur toute la
  /// semaine ; les plus récentes semaines d'abord.
  static List<CountryGame> plan(
    List<List<CountryGame>> weeks,
    bool Function(CountryGame game) analysed, {
    int extra = 0,
  }) {
    final remaining = [
      for (final week in weeks) [for (final game in week) if (!analysed(game)) game]
    ];
    final counts = [for (final week in weeks) week.where(analysed).length];
    final wanted = [for (final count in counts) count < perWeek ? perWeek - count : 0];
    var left = extra;
    while (left > 0) {
      int? best;
      for (var i = weeks.length - 1; i >= 0; i--) {
        if (wanted[i] >= remaining[i].length) continue;
        if (best == null || counts[i] + wanted[i] < counts[best] + wanted[best]) best = i;
      }
      if (best == null) break;
      wanted[best]++;
      left--;
    }
    return [
      for (var i = weeks.length - 1; i >= 0; i--) ...spread(remaining[i], wanted[i]),
    ];
  }

  /// [count] semaines de la carte d'après les analyses [analyses] des
  /// parties [games] (celles sans analyse ne comptent pas).
  static List<TrendWeek> weeks(
    Iterable<CountryGame> games,
    GameMoveAnalysis? Function(CountryGame game) analyses,
    DateTime now,
    int count,
  ) {
    final byWeek = QualityTrendService.byWeek(games, now, count);
    return [
      for (final (index, week) in byWeek.indexed) _week(weekStart(index, now, count), week, analyses),
    ];
  }

  static TrendWeek _week(DateTime start, List<CountryGame> games, GameMoveAnalysis? Function(CountryGame) analyses) {
    var count = 0, playerMoves = 0, opponentMoves = 0, rated = 0;
    var playerSum = 0.0, opponentSum = 0.0, ratingSum = 0.0;
    for (final game in games) {
      final accuracy = analyses(game)?.accuracy;
      if (accuracy == null) continue;
      final player = _side(accuracy.player), opponent = _side(accuracy.opponent);
      if (player.count == 0) continue;
      count++;
      playerSum += player.sum;
      playerMoves += player.count;
      opponentSum += opponent.sum;
      opponentMoves += opponent.count;
      if (game.opponentRating case final rating?) {
        ratingSum += rating;
        rated++;
      }
    }
    return TrendWeek(
      start,
      count,
      playerMoves == 0 ? null : playerSum / playerMoves,
      opponentMoves == 0 ? null : opponentSum / opponentMoves,
      rated == 0 ? null : ratingSum / rated,
    );
  }

  /// Moyenne de [value] sur les semaines [weeks] qui en ont une, pondérée
  /// par leurs parties ; null sans semaine.
  static double? _average(Iterable<TrendWeek> weeks, double? Function(TrendWeek week) value) {
    var sum = 0.0, games = 0;
    for (final week in weeks) {
      final v = value(week);
      if (v == null || week.games == 0) continue;
      sum += v * week.games;
      games += week.games;
    }
    return games == 0 ? null : sum / games;
  }

  /// Valeurs du début et de la fin de la période : moyenne des premières
  /// et des dernières semaines analysées ([edgeWeeks] au plus, la moitié
  /// sinon) ; null s'il y a moins de [minWeeks] semaines analysées.
  static ({double from, double to})? edges(List<TrendWeek> weeks, double? Function(TrendWeek week) value) {
    final analysed = [for (final week in weeks) if (week.games > 0 && value(week) != null) week];
    if (analysed.length < minWeeks) return null;
    final edge = analysed.length ~/ 2 < edgeWeeks ? analysed.length ~/ 2 : edgeWeeks;
    final from = _average(analysed.take(edge), value);
    final to = _average(analysed.skip(analysed.length - edge), value);
    return from == null || to == null ? null : (from: from, to: to);
  }

  /// Ce que montre l'évolution de [weeks].
  static TrendVerdict verdict(List<TrendWeek> weeks) {
    final player = edges(weeks, (week) => week.player);
    final opponent = edges(weeks, (week) => week.opponent);
    if (player == null || opponent == null) return TrendVerdict.unknown;
    final p = player.to - player.from, o = opponent.to - opponent.from;
    final playerDown = p <= -threshold, playerUp = p >= threshold;
    final opponentsUp = o >= threshold, opponentsDown = o <= -threshold;
    if (playerDown && opponentsUp) return TrendVerdict.both;
    if (playerDown) return TrendVerdict.playerDown;
    if (opponentsUp) return TrendVerdict.opponentsUp;
    if (playerUp) return TrendVerdict.playerUp;
    if (opponentsDown) return TrendVerdict.opponentsDown;
    return TrendVerdict.stable;
  }
}
