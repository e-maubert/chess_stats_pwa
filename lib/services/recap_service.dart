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

  /// Points du joueur et de l'adversaire, comme aux échecs (nulle = ½).
  double get points => wins + draws / 2;
  double get opponentPoints => losses + draws / 2;

  /// Verdict du duel selon la part des points du joueur.
  RivalVerdict get verdict {
    if (wins == losses) return RivalVerdict.even;
    final share = points / games;
    if (share >= 0.75) return RivalVerdict.dominating;
    if (share <= 0.25) return RivalVerdict.nemesis;
    return share > 0.5 ? RivalVerdict.ahead : RivalVerdict.behind;
  }

  /// Score lisible : « 6½ », « ½ », « 2 ».
  static String formatPoints(double points) {
    final whole = points.floor();
    final half = points - whole >= 0.5;
    if (!half) return '$whole';
    return whole == 0 ? '½' : '$whole½';
  }

  OpponentRecord _add(String result) => OpponentRecord(
        name: name,
        wins: wins + (result == 'win' ? 1 : 0),
        draws: draws + (result == 'draw' ? 1 : 0),
        losses: losses + (result == 'loss' ? 1 : 0),
      );
}

/// Verdict d'un duel : du joueur qui domine (au moins ¾ des points) à
/// l'adversaire « bête noire » (au plus ¼), en passant par l'égalité
/// (autant de victoires que de défaites).
enum RivalVerdict { dominating, ahead, even, behind, nemesis }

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

/// La plus longue série de victoires : premier et dernier jour, toujours en
/// cours (la dernière partie en fait partie), points gagnés pendant la
/// série (null si inconnus).
class WinStreak {
  final DateTime? start;
  final DateTime? end;
  final bool ongoing;
  final int? ratingGain;

  const WinStreak({this.start, this.end, this.ongoing = false, this.ratingGain});
}

/// Plus belle victoire : l'adversaire battu, son classement, la cadence et
/// l'écart avec le joueur (null s'il n'était pas mieux classé), et
/// l'adresse de la partie sur chess.com (null si absente ou d'un autre site).
class BestWin {
  final String opponent;
  final int opponentRating;
  final String timeClass;
  final int? gap;
  final String? url;

  const BestWin({required this.opponent, required this.opponentRating, required this.timeClass, this.gap, this.url});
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

  /// Détails de cette série ; null sans victoire.
  final WinStreak? winStreak;

  /// Plus belle victoire de la période ; null sans victoire.
  final BestWin? bestWin;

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

  /// Parties et résultats de chacune des 24 heures (vide sans heure connue).
  final List<HourStats> hours;

  /// Heure assez jouée où le joueur réussit le mieux (au moins 50 %), et
  /// celle où il réussit le moins (moins de 50 %) ; null sinon.
  final HourStats? bestHour;
  final HourStats? worstHour;

  /// Jour de la semaine le plus joué (1 = lundi … 7 = dimanche), null sans
  /// date.
  final int? favoriteWeekday;

  /// Part minimale des parties pour juger une heure (en plus de
  /// [PlayingHoursService.minGames]) : une heure à 5 parties sur 600 ne
  /// dit rien.
  static const double judgedHourShare = 0.03;
  final int busiestDayGames;

  /// Parties par jour sur les [activityDays] derniers jours, du plus ancien
  /// (vide si le premier jour est inconnu) au plus récent ([lastDay]).
  final List<int> dailyGames;
  final DateTime? lastDay;

  /// Jours avec au moins une partie, et plus longue suite de jours
  /// consécutifs joués, sur ces [activityDays] jours.
  final int activeDays;
  final int longestActiveRun;

  /// Temps passé à jouer : durée des parties en direct (hors
  /// correspondance), d'après leurs heures de début et de fin.
  final Duration playTime;

  /// Nombre de jours du calendrier d'activité (le bilan porte sur 30 jours).
  static const int activityDays = 30;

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
    this.winStreak,
    this.bestWin,
    this.ratingChange,
    this.peakRating,
    this.ratingCurve = const [],
    this.opponentAverage,
    this.strongestOpponent,
    this.favoriteHour,
    this.busiestDay,
    this.hours = const [],
    this.bestHour,
    this.worstHour,
    this.favoriteWeekday,
    this.busiestDayGames = 0,
    this.dailyGames = const [],
    this.lastDay,
    this.activeDays = 0,
    this.longestActiveRun = 0,
    this.playTime = Duration.zero,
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
    DateTime? today,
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

    // Plus longue série de victoires (à égalité, la plus récente) : ses
    // parties, de [streakFrom] à [streakTo] inclus.
    var streak = 0;
    var longest = 0;
    var streakTo = -1;
    for (final (i, game) in chronological.indexed) {
      streak = game.result == 'win' ? streak + 1 : 0;
      if (streak > 0 && streak >= longest) {
        longest = streak;
        streakTo = i;
      }
    }
    final streakGames =
        longest == 0 ? const <CountryGame>[] : chronological.sublist(streakTo - longest + 1, streakTo + 1);
    final streakInfo = streakGames.isEmpty
        ? null
        : WinStreak(
            start: (dayOf ?? localDay)(streakGames.first),
            end: (dayOf ?? localDay)(streakGames.last),
            ongoing: streakTo == chronological.length - 1,
            ratingGain: _streakGain(chronological, streakTo - longest + 1, streakGames),
          );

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
    final noHour = hours.every((h) => h.games == 0);
    final favoriteHour = noHour ? null : hours.reduce((a, b) => b.games > a.games ? b : a).hour;
    // Meilleure heure et heure à éviter, seulement si elles disent vraiment
    // quelque chose (au-dessus / en dessous de 50 %).
    final total = hours.fold(0, (sum, h) => sum + h.games);
    final minGames = (total * PlayerRecap.judgedHourShare).ceil();
    final extremes = PlayingHoursService.bestAndWorst([
      for (final h in hours)
        if (h.games >= minGames) h,
    ]);
    final bestHour = extremes != null && extremes.best.score >= 0.5 ? extremes.best : null;
    final worst = extremes?.worst;
    final worstHour = worst != null && worst.score < 0.5 && worst.hour != extremes!.best.hour ? worst : null;

    // Jour le plus chargé.
    final byDay = <DateTime, int>{};
    for (final game in games) {
      final day = (dayOf ?? localDay)(game);
      if (day != null) byDay[day] = (byDay[day] ?? 0) + 1;
    }
    // Calendrier d'activité : les 30 derniers jours jusqu'à aujourd'hui
    // (ou, sans date du jour, jusqu'au jour de la dernière partie).
    final lastDay = today == null
        ? (byDay.isEmpty ? null : byDay.keys.reduce((a, b) => a.isAfter(b) ? a : b))
        : DateTime(today.year, today.month, today.day);
    // Jours comparés par année / mois / jour (local ou UTC selon [dayOf]).
    final byDate = {for (final e in byDay.entries) (e.key.year, e.key.month, e.key.day): e.value};
    int gamesOn(DateTime day) => byDate[(day.year, day.month, day.day)] ?? 0;
    final daily = lastDay == null
        ? <int>[]
        : [
            for (var i = PlayerRecap.activityDays - 1; i >= 0; i--)
              gamesOn(DateTime(lastDay.year, lastDay.month, lastDay.day - i)),
          ];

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
      winStreak: streakInfo,
      bestWin: _bestWin(games),
      ratingChange: ratings.isEmpty ? null : ratings.last - ratings.first,
      peakRating: ratings.isEmpty ? null : ratings.reduce((a, b) => a > b ? a : b),
      ratingCurve: ratingCurve,
      opponentAverage:
          opponentRatings.isEmpty ? null : (opponentRatings.reduce((a, b) => a + b) / opponentRatings.length).round(),
      strongestOpponent: opponentRatings.isEmpty ? null : opponentRatings.reduce((a, b) => a > b ? a : b),
      favoriteHour: favoriteHour,
      busiestDay: busiestDay,
      hours: noHour ? const [] : hours,
      bestHour: bestHour,
      worstHour: worstHour,
      favoriteWeekday: _favoriteWeekday(byDay),
      busiestDayGames: busiestDay == null ? 0 : byDay[busiestDay]!,
      dailyGames: daily,
      lastDay: lastDay,
      activeDays: daily.where((count) => count > 0).length,
      longestActiveRun: _longestRun(daily),
      playTime: _playTime(games),
      topOpponent: topOpponent,
      weakOpening: showWeak ? opening(weak.stats, weak.color) : null,
    );
  }

  /// Points gagnés pendant la série ([streak], commençant à [from] dans
  /// [chronological]) : dernier classement de la série moins le classement
  /// de la partie précédente dans la même cadence. null si la série mêle
  /// plusieurs cadences, contient une partie non classée, ou s'il n'y a
  /// pas de partie avant elle.
  static int? _streakGain(List<CountryGame> chronological, int from, List<CountryGame> streak) {
    final timeClass = streak.first.timeClass;
    if (streak.any((g) => g.timeClass != timeClass || !g.rated || g.rating == null)) return null;
    for (var i = from - 1; i >= 0; i--) {
      final game = chronological[i];
      if (game.timeClass == timeClass && game.rated && game.rating != null) {
        return streak.last.rating! - game.rating!;
      }
    }
    return null;
  }

  /// Plus belle victoire : celle contre l'adversaire le plus au-dessus du
  /// joueur (écart de classement dans la même partie, comparable d'une
  /// cadence à l'autre) ; sans victoire contre plus fort, celle contre
  /// l'adversaire le mieux classé. À égalité, la plus récente. null sans
  /// victoire au classement connu.
  static BestWin? _bestWin(List<CountryGame> games) {
    CountryGame? best;
    int score(CountryGame g) => g.opponentRating! - (g.rating ?? g.opponentRating!);
    for (final game in games) {
      if (game.result != 'win' || game.opponentRating == null) continue;
      if (best == null) {
        best = game;
        continue;
      }
      final byGap = score(game).compareTo(score(best));
      final aboveOnly = score(game) > 0 || score(best) > 0;
      final better = aboveOnly
          ? byGap > 0 || (byGap == 0 && _isAfter(game, best))
          : game.opponentRating! > best.opponentRating! ||
              (game.opponentRating == best.opponentRating && _isAfter(game, best));
      if (better) best = game;
    }
    if (best == null) return null;
    final gap = best.rating == null ? null : best.opponentRating! - best.rating!;
    return BestWin(
      opponent: best.opponent,
      opponentRating: best.opponentRating!,
      timeClass: best.timeClass,
      gap: gap != null && gap > 0 ? gap : null,
      url: _chessComUrl(best.url),
    );
  }

  /// [url] seulement si c'est une page https de chess.com (lien ouvert
  /// tel quel dans un nouvel onglet).
  static String? _chessComUrl(String? url) {
    final uri = url == null ? null : Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return null;
    return uri.host == 'chess.com' || uri.host.endsWith('.chess.com') ? url : null;
  }

  /// Jour de la semaine qui totalise le plus de parties (à égalité, le
  /// premier de la semaine).
  static int? _favoriteWeekday(Map<DateTime, int> byDay) {
    if (byDay.isEmpty) return null;
    final byWeekday = List.filled(8, 0);
    for (final MapEntry(key: day, value: count) in byDay.entries) {
      byWeekday[day.weekday] += count;
    }
    var best = 1;
    for (var weekday = 2; weekday <= 7; weekday++) {
      if (byWeekday[weekday] > byWeekday[best]) best = weekday;
    }
    return best;
  }

  /// Plus longue suite de jours consécutifs avec au moins une partie.
  static int _longestRun(List<int> daily) {
    var longest = 0;
    var current = 0;
    for (final count in daily) {
      current = count > 0 ? current + 1 : 0;
      if (current > longest) longest = current;
    }
    return longest;
  }

  /// Durée cumulée des parties en direct ; les parties par correspondance
  /// et les durées aberrantes (heures manquantes, plus de 4 h) sont
  /// écartées.
  static Duration _playTime(List<CountryGame> games) {
    var total = Duration.zero;
    for (final game in games) {
      final start = game.startTime;
      final end = game.endTime;
      if (game.timeClass == 'daily' || start == null || end == null) continue;
      final length = end.difference(start);
      if (length > Duration.zero && length <= const Duration(hours: 4)) total += length;
    }
    return total;
  }

  static bool _isAfter(CountryGame a, CountryGame b) =>
      a.endTime != null && (b.endTime == null || a.endTime!.isAfter(b.endTime!));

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

/// Paliers de la série de victoires (échelle d'émojis du bilan).
abstract final class StreakTiers {
  /// Nombre de victoires d'affilée qui ouvre chaque palier, du plus bas au
  /// plus haut.
  static const List<int> thresholds = [2, 3, 5, 7, 10, 15, 20];

  /// Écart jusqu'au palier suivant au-delà duquel on ne le mentionne pas
  /// (un objectif trop lointain décourage plus qu'il ne motive).
  static const int goalReach = 3;

  /// Palier atteint (index dans [thresholds]) ; -1 sous le premier.
  static int of(int streak) {
    var tier = -1;
    for (var i = 0; i < thresholds.length; i++) {
      if (streak >= thresholds[i]) tier = i;
    }
    return tier;
  }

  /// Palier suivant s'il est à portée ([goalReach] victoires au plus) ;
  /// null au dernier palier ou s'il est trop loin.
  static int? nextWithinReach(int streak) {
    final next = of(streak) + 1;
    if (next >= thresholds.length) return null;
    return thresholds[next] - streak <= goalReach ? next : null;
  }
}
