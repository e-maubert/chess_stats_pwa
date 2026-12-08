import '../models/country_game.dart';
import '../models/opening_family.dart';
import '../models/opening_family_stats.dart';
import 'opening_stats_service.dart';
import 'playing_hours_service.dart';

/// Bilan d'un adversaire affronté plusieurs fois.
class OpponentRecord {
  final String name;
  final int wins;
  final int draws;
  final int losses;

  const OpponentRecord({required this.name, this.wins = 0, this.draws = 0, this.losses = 0});

  int get games => wins + draws + losses;

  OpponentRecord _add(String result) => OpponentRecord(
        name: name,
        wins: wins + (result == 'win' ? 1 : 0),
        draws: draws + (result == 'draw' ? 1 : 0),
        losses: losses + (result == 'loss' ? 1 : 0),
      );
}

/// Faits marquants d'un joueur sur une période, façon « bilan de l'année » :
/// quelques chiffres simples, chacun null quand il n'y a pas de quoi le
/// calculer.
/// Une ouverture du bilan : famille jouée avec une couleur, ses chiffres et
/// la suite de coups que le joueur y joue le plus souvent.
class RecapOpening {
  final String family;

  /// 'white' ou 'black'.
  final String color;
  final int games;
  final double winRate;

  /// Premiers demi-coups (SAN) communs à la plupart de ces parties, pour
  /// montrer l'ouverture sur un échiquier ; vide si inconnus.
  final List<String> line;

  const RecapOpening({
    required this.family,
    required this.color,
    required this.games,
    required this.winRate,
    this.line = const [],
  });

  bool get white => color == 'white';
}

/// Classement en fin de journée.
typedef RatingPoint = ({DateTime day, int rating});

class PlayerRecap {
  final int games;
  final int wins;
  final int draws;
  final int losses;

  /// Cadence la plus jouée et son nombre de parties.
  final String? favoriteTimeClass;
  final int favoriteTimeClassGames;

  /// Famille d'ouvertures la plus jouée avec les blancs et avec les noirs
  /// (ouvertures inconnues écartées) ; null pour une couleur dont aucune
  /// ouverture n'a été jouée [RecapService.minFavoriteGames] fois.
  final RecapOpening? favoriteWhite;
  final RecapOpening? favoriteBlack;

  /// Couple (famille, couleur) le plus réussi parmi ceux assez joués
  /// ([RecapService.minOpeningGames]), s'il n'est pas déjà l'ouverture
  /// fétiche de sa couleur et rapporte au moins la moitié des points.
  final RecapOpening? bestOpening;

  /// Plus longue série de victoires consécutives.
  final int longestWinStreak;

  /// Classement de la cadence la plus jouée : variation (dernier − premier
  /// classement connu) et plus haut atteint ; null sans parties classées.
  final int? ratingChange;
  final int? peakRating;

  /// Classement de la cadence la plus jouée en fin de chaque journée jouée
  /// (parties classées), du plus ancien au plus récent : la courbe du
  /// bilan. Vide sans parties classées.
  final List<RatingPoint> ratingCurve;

  /// Classement moyen (arrondi) et plus haut des adversaires dans la
  /// cadence la plus jouée ; null si inconnus. Montrés quand il n'y a pas
  /// de courbe (parties non classées).
  final int? opponentAverage;
  final int? strongestOpponent;

  /// Assez de journées pour tracer une courbe.
  bool get hasRatingCurve => ratingCurve.length >= 2;

  /// Heure de début (0 à 23) la plus fréquente.
  final int? favoriteHour;

  /// Jour le plus chargé et son nombre de parties.
  final DateTime? busiestDay;
  final int busiestDayGames;

  /// Adversaire le plus affronté (au moins deux parties).
  final OpponentRecord? topOpponent;

  /// Point faible : couple (famille, couleur) le moins réussi parmi ceux
  /// assez joués ([RecapService.minOpeningGames]) ; null s'il y en a moins
  /// de deux.
  final RecapOpening? weakOpening;

  const PlayerRecap({
    required this.games,
    required this.wins,
    required this.draws,
    required this.losses,
    this.favoriteTimeClass,
    this.favoriteTimeClassGames = 0,
    this.favoriteWhite,
    this.favoriteBlack,
    this.bestOpening,
    this.longestWinStreak = 0,
    this.ratingChange,
    this.peakRating,
    this.ratingCurve = const [],
    this.opponentAverage,
    this.strongestOpponent,
    this.favoriteHour,
    this.busiestDay,
    this.busiestDayGames = 0,
    this.topOpponent,
    this.weakOpening,
  });

  /// Score comme en tournoi : (victoires + ½ nulles) / parties.
  double get score => games > 0 ? (wins + draws / 2) / games : 0;

  /// Part des parties gagnées, celle affichée.
  double get winRate => games > 0 ? wins / games : 0;
}

/// Ambiance de l'heure préférée : une phrase (et, plus tard, une
/// illustration) par créneau.
enum HourMood {
  /// 5 h – 8 h.
  earlyBird,

  /// 9 h – 11 h.
  morning,

  /// 12 h – 13 h.
  lunch,

  /// 14 h – 17 h.
  afternoon,

  /// 18 h – 21 h.
  evening,

  /// 22 h – 4 h.
  nightOwl,
}

/// Ambiance du nombre de parties sur la période.
enum VolumeMood {
  /// 1 à 9 parties.
  casual,

  /// 10 à 49.
  regular,

  /// 50 à 199.
  everyDay,

  /// 200 à 499.
  enthusiast,

  /// 500 et plus.
  nonStop,
}

/// Teinte d'une pastille de résultat : verte, grise ou rouge.
enum RateTone { good, neutral, bad }

/// Ambiance du score (victoires + ½ nulles).
enum ScoreMood {
  /// 70 % et plus.
  dominant,

  /// 55 à 69 %.
  winning,

  /// 45 à 54 %.
  balanced,

  /// 30 à 44 %.
  tough,

  /// Moins de 30 %.
  learning,
}

/// Calcule le bilan simplifié affiché entre la recherche et la page des
/// stats.
class RecapService {
  /// Parties minimum pour qu'une ouverture soit « la plus réussie ».
  static const int minOpeningGames = 5;

  /// Parties minimum pour qu'une couleur ait son « ouverture fétiche ».
  static const int minFavoriteGames = 3;

  /// Longueur maximale (demi-coups) de la suite montrée sur l'échiquier.
  static const int maxLinePlies = 10;

  /// Suite de coups la plus jouée dans [games] : à chaque demi-coup, le
  /// coup le plus fréquent parmi les parties qui suivent encore la suite
  /// (à égalité, ordre alphabétique) ; s'arrête dès que moins d'un quart
  /// des parties aux coups connus (ou moins de deux) la suivraient, ou à
  /// [maxPlies]. Un quart plutôt que la moitié : les réponses de
  /// l'adversaire varient beaucoup (après 1.c4, aucune n'est majoritaire).
  static List<String> commonLine(List<CountryGame> games, {int maxPlies = maxLinePlies}) {
    final known = [
      for (final g in games)
        if (g.openingMoves != null && g.openingMoves!.isNotEmpty) g.openingMoves!,
    ];
    final line = <String>[];
    var following = known;
    while (line.length < maxPlies) {
      final ply = line.length;
      final counts = <String, int>{};
      for (final moves in following) {
        if (moves.length > ply) counts[moves[ply]] = (counts[moves[ply]] ?? 0) + 1;
      }
      final move = _maxKey(counts);
      if (move == null) break;
      final next = [
        for (final moves in following)
          if (moves.length > ply && moves[ply] == move) moves,
      ];
      if (next.length < 2 || next.length * 4 < known.length) break;
      line.add(move);
      following = next;
    }
    return line;
  }

  /// Ambiance d'une heure de début (0 à 23).
  static HourMood hourMood(int hour) {
    if (hour >= 5 && hour < 9) return HourMood.earlyBird;
    if (hour >= 9 && hour < 12) return HourMood.morning;
    if (hour >= 12 && hour < 14) return HourMood.lunch;
    if (hour >= 14 && hour < 18) return HourMood.afternoon;
    if (hour >= 18 && hour < 22) return HourMood.evening;
    return HourMood.nightOwl;
  }

  /// Ambiance d'un nombre de parties sur la période du bilan.
  static VolumeMood volumeMood(int games) {
    if (games < 10) return VolumeMood.casual;
    if (games < 50) return VolumeMood.regular;
    if (games < 200) return VolumeMood.everyDay;
    if (games < 500) return VolumeMood.enthusiast;
    return VolumeMood.nonStop;
  }

  /// Ambiance d'un score entre 0 et 1, d'après le pourcentage arrondi
  /// affiché : la phrase ne contredit jamais le chiffre lu.
  /// Teinte de la pastille d'une part de victoires : verte à partir de
  /// 55 %, grise de 45 à 54 %, rouge en dessous (mêmes seuils que
  /// [scoreMood], sur le pourcentage arrondi affiché).
  static RateTone winRateTone(double winRate) => switch (scoreMood(winRate)) {
        ScoreMood.dominant || ScoreMood.winning => RateTone.good,
        ScoreMood.balanced => RateTone.neutral,
        ScoreMood.tough || ScoreMood.learning => RateTone.bad,
      };

  static ScoreMood scoreMood(double score) {
    final percent = (score * 100).round();
    if (percent >= 70) return ScoreMood.dominant;
    if (percent >= 55) return ScoreMood.winning;
    if (percent >= 45) return ScoreMood.balanced;
    if (percent >= 30) return ScoreMood.tough;
    return ScoreMood.learning;
  }

  /// Moyenne arrondie de parties par semaine et par jour sur [days] jours.
  static int perWeek(int games, int days) => (games * 7 / days).round();
  static int perDay(int games, int days) => (games / days).round();

  static const String _unknownOpening = 'Unknown-Opening';

  /// Bilan des [games] (déjà limitées à la période) ; null s'il n'y en a
  /// aucune. [hourOf] et [dayOf] donnent l'heure et le jour d'une partie
  /// (par défaut en heure locale).
  static PlayerRecap? build(
    List<CountryGame> games, {
    int? Function(CountryGame)? hourOf,
    DateTime? Function(CountryGame)? dayOf,
  }) {
    if (games.isEmpty) return null;

    int count(String result) => games.where((g) => g.result == result).length;

    // Cadence la plus jouée (à égalité : ordre alphabétique, stable).
    final byTimeClass = _countBy(games, (g) => g.timeClass);
    final favoriteTimeClass = _maxKey(byTimeClass);

    // Ouvertures, par couleur (une Sicilienne avec les blancs n'est pas
    // celle des noirs) : la plus jouée de chaque couleur, puis la plus et la
    // moins réussie de tous les couples (famille, couleur) assez joués.
    // Classement au score (une nulle compte pour moitié), affichage en part
    // de victoires, plus parlante.
    double scoreOf(OpeningFamilyStats o) => (o.wins + o.draws / 2) / o.totalGames;
    final byColor = {
      for (final color in const ['white', 'black'])
        color:
            OpeningStatsService.aggregate(games, playerColor: color).where((o) => o.name != _unknownOpening).toList(),
    };
    RecapOpening opening(OpeningFamilyStats o, String color) => RecapOpening(
          family: o.name,
          color: color,
          games: o.totalGames,
          winRate: o.wins / o.totalGames,
          line: commonLine([
            for (final g in games)
              if (g.playerColor == color && OpeningFamily.getFamilyName(g.opening) == o.name) g,
          ]),
        );
    RecapOpening? favoriteOf(String color) {
      final list = byColor[color]!;
      return list.isEmpty || list.first.totalGames < minFavoriteGames ? null : opening(list.first, color);
    }

    final favoriteWhite = favoriteOf('white');
    final favoriteBlack = favoriteOf('black');
    final candidates = [
      for (final entry in byColor.entries)
        for (final o in entry.value)
          if (o.totalGames >= minOpeningGames) (stats: o, color: entry.key),
    ]..sort((a, b) {
        final byScore = scoreOf(b.stats).compareTo(scoreOf(a.stats));
        return byScore != 0 ? byScore : b.stats.totalGames.compareTo(a.stats.totalGames);
      });
    bool isFavorite(({OpeningFamilyStats stats, String color}) c) =>
        (c.color == 'white' ? favoriteWhite : favoriteBlack)?.family == c.stats.name;
    final best = candidates.isEmpty ? null : candidates.first;
    final showBest = best != null && !isFavorite(best) && scoreOf(best.stats) >= 0.5;
    // La moins réussie : dernière du classement (à score égal, la plus
    // jouée), à condition d'en avoir au moins deux à comparer.
    final weak = candidates.length < 2
        ? null
        : candidates.reduce((a, b) {
            final byScore = scoreOf(a.stats).compareTo(scoreOf(b.stats));
            if (byScore != 0) return byScore < 0 ? a : b;
            return a.stats.totalGames >= b.stats.totalGames ? a : b;
          });
    final showWeak = weak != null && scoreOf(weak.stats) < scoreOf(best!.stats);

    DateTime? localDay(CountryGame g) {
      final end = g.endTime?.toLocal();
      return end == null ? null : DateTime(end.year, end.month, end.day);
    }

    // Ordre chronologique pour la série et le classement.
    final chronological = games.where((g) => g.endTime != null).toList()
      ..sort((a, b) => a.endTime!.compareTo(b.endTime!));

    var streak = 0;
    var longest = 0;
    for (final game in chronological) {
      streak = game.result == 'win' ? streak + 1 : 0;
      if (streak > longest) longest = streak;
    }

    // Parties classées de la cadence la plus jouée.
    bool counts(CountryGame g) => g.timeClass == favoriteTimeClass && g.rated && g.rating != null;
    final ratings = [
      for (final game in chronological)
        if (counts(game)) game.rating!,
    ];

    // Courbe : dernier classement de chaque journée (parties dans l'ordre
    // chronologique, la dernière du jour l'emporte).
    final ratingByDay = <DateTime, int>{};
    for (final game in chronological) {
      if (!counts(game)) continue;
      final day = (dayOf ?? localDay)(game);
      if (day != null) ratingByDay[day] = game.rating!;
    }
    final ratingCurve = [
      for (final entry in ratingByDay.entries) (day: entry.key, rating: entry.value),
    ]..sort((a, b) => a.day.compareTo(b.day));

    // Niveau des adversaires dans la cadence la plus jouée.
    final opponentRatings = [
      for (final game in games)
        if (game.timeClass == favoriteTimeClass && game.opponentRating != null) game.opponentRating!,
    ];

    // Heure favorite.
    final hours = PlayingHoursService.aggregate(games, hourOf: hourOf);
    final favoriteHour =
        hours.every((h) => h.games == 0) ? null : hours.reduce((a, b) => b.games > a.games ? b : a).hour;

    // Jour le plus chargé.
    final byDay = <DateTime, int>{};
    for (final game in games) {
      final day = (dayOf ?? localDay)(game);
      if (day != null) byDay[day] = (byDay[day] ?? 0) + 1;
    }
    DateTime? busiestDay;
    for (final entry in byDay.entries) {
      final current = busiestDay == null ? 0 : byDay[busiestDay]!;
      // À égalité, le jour le plus récent.
      if (entry.value > current || (entry.value == current && entry.key.isAfter(busiestDay!))) {
        busiestDay = entry.key;
      }
    }

    // Adversaire le plus affronté (pseudo sans distinction de casse).
    final opponents = <String, OpponentRecord>{};
    for (final game in games) {
      final key = game.opponent.toLowerCase();
      opponents[key] = (opponents[key] ?? OpponentRecord(name: game.opponent))._add(game.result);
    }
    OpponentRecord? topOpponent;
    for (final record in opponents.values) {
      if (record.games < 2) continue;
      if (topOpponent == null ||
          record.games > topOpponent.games ||
          (record.games == topOpponent.games &&
              record.name.toLowerCase().compareTo(topOpponent.name.toLowerCase()) < 0)) {
        topOpponent = record;
      }
    }

    return PlayerRecap(
      games: games.length,
      wins: count('win'),
      draws: count('draw'),
      losses: count('loss'),
      favoriteTimeClass: favoriteTimeClass,
      favoriteTimeClassGames: favoriteTimeClass == null ? 0 : byTimeClass[favoriteTimeClass]!,
      favoriteWhite: favoriteWhite,
      favoriteBlack: favoriteBlack,
      bestOpening: showBest ? opening(best.stats, best.color) : null,
      longestWinStreak: longest,
      ratingChange: ratings.isEmpty ? null : ratings.last - ratings.first,
      peakRating: ratings.isEmpty ? null : ratings.reduce((a, b) => a > b ? a : b),
      ratingCurve: ratingCurve,
      opponentAverage:
          opponentRatings.isEmpty ? null : (opponentRatings.reduce((a, b) => a + b) / opponentRatings.length).round(),
      strongestOpponent: opponentRatings.isEmpty ? null : opponentRatings.reduce((a, b) => a > b ? a : b),
      favoriteHour: favoriteHour,
      busiestDay: busiestDay,
      busiestDayGames: busiestDay == null ? 0 : byDay[busiestDay]!,
      topOpponent: topOpponent,
      weakOpening: showWeak ? opening(weak.stats, weak.color) : null,
    );
  }

  static Map<String, int> _countBy(List<CountryGame> games, String Function(CountryGame) key) {
    final counts = <String, int>{};
    for (final game in games) {
      counts[key(game)] = (counts[key(game)] ?? 0) + 1;
    }
    return counts;
  }

  /// Clé la plus fréquente (à égalité : la première dans l'ordre
  /// alphabétique) ; null si [counts] est vide.
  static String? _maxKey(Map<String, int> counts) {
    String? best;
    for (final entry in counts.entries) {
      if (best == null ||
          entry.value > counts[best]! ||
          (entry.value == counts[best]! && entry.key.compareTo(best) < 0)) {
        best = entry.key;
      }
    }
    return best;
  }
}
