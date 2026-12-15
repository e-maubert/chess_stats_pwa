import '../models/country_game.dart';

/// Un point de la courbe de classement : classement après une partie.
class RatingPoint {
  final DateTime time;
  final int rating;

  const RatingPoint(this.time, this.rating);
}

/// Courbe de classement d'une cadence (au moins un point).
class RatingSeries {
  final String timeClass;
  final List<RatingPoint> points;

  const RatingSeries(this.timeClass, this.points);

  /// Classement après la dernière partie.
  int get current => points.last.rating;

  /// Variation depuis la première partie de la période.
  int get change => RatingHistoryService.change(points);
}

/// Tendance du classement d'une cadence pour des parties filtrées : somme
/// des points gagnés ou perdus et nombre de parties comptées.
class RatingTrend {
  final String timeClass;
  final int points;
  final int games;

  /// Classement actuel de la cadence (après la dernière partie classée,
  /// toutes couleurs), pour situer le niveau ; null sans partie classée.
  final int? current;

  const RatingTrend(this.timeClass, {required this.points, required this.games, this.current});
}

/// Évolution du classement sur la période, calculée à partir des parties.
class RatingHistoryService {
  /// Classement après chaque partie classée de la cadence [timeClass],
  /// dans l'ordre chronologique. Les parties sans classement ou sans date
  /// sont ignorées.
  ///
  /// [start] : classement d'avant la période (voir [startingRatings]),
  /// ajouté en tête s'il y a au moins une partie : la courbe part du début
  /// de la période et la variation compte aussi sa première partie.
  static List<RatingPoint> history(List<CountryGame> games, String timeClass, {RatingPoint? start}) {
    final points = [
      for (final game in _rated(games, timeClass)) RatingPoint(game.endTime!, game.rating!),
    ];
    if (start != null && points.isNotEmpty) points.insert(0, start);
    return points;
  }

  /// Classement de chaque cadence au début de la période qui commence à
  /// [from] : celui de la dernière partie classée jouée avant, parmi
  /// [allGames] (toutes les parties chargées, pas seulement celles de la
  /// période). Le point est daté de [from]. Cadence absente : aucune partie
  /// classée avant [from] dans [allGames].
  static Map<String, RatingPoint> startingRatings(List<CountryGame> allGames, DateTime from) {
    final before = <String, CountryGame>{};
    for (final game in allGames) {
      if (!_isRated(game) || !game.endTime!.isBefore(from)) continue;
      final previous = before[game.timeClass];
      if (previous == null || game.endTime!.isAfter(previous.endTime!)) before[game.timeClass] = game;
    }
    return {for (final entry in before.entries) entry.key: RatingPoint(from, entry.value.rating!)};
  }

  /// Cadences à classement (bullet, blitz, rapide) jouées en partie classée
  /// depuis [from] dont le classement de départ n'est pas dans [known] : il
  /// faut le chercher dans des parties plus anciennes.
  static Set<String> missingStarts(List<CountryGame> games, DateTime from, Set<String> known) => {
        for (final game in games)
          if (_isRated(game) &&
              ratedTimeClasses.contains(game.timeClass) &&
              !game.endTime!.isBefore(from) &&
              !known.contains(game.timeClass))
            game.timeClass,
      };

  /// Cadences qui ont une courbe de classement.
  static const List<String> ratedTimeClasses = ['bullet', 'blitz', 'rapid'];

  static bool _isRated(CountryGame game) => game.rated && game.rating != null && game.endTime != null;

  /// Parties classées de [timeClass], de la plus ancienne à la plus récente.
  static List<CountryGame> _rated(List<CountryGame> games, String timeClass) => [
        for (final game in games)
          if (_isRated(game) && game.timeClass == timeClass) game,
      ]..sort((a, b) => a.endTime!.compareTo(b.endTime!));

  /// Variation entre le premier et le dernier point : chess.com ne donne
  /// que le classement après chaque partie, le point de départ est donc le
  /// classement d'avant la période s'il est connu, sinon la première partie
  /// de la période. 0 s'il n'y a pas de point.
  static int change(List<RatingPoint> points) =>
      points.isEmpty ? 0 : points.last.rating - points.first.rating;

  /// Points de classement gagnés ou perdus en [timeClass] par les parties
  /// retenues par [include] (ex. une couleur).
  ///
  /// chess.com ne donne que le classement après chaque partie : l'écart se
  /// calcule avec la partie classée précédente de la même cadence, parmi
  /// TOUTES les parties (avant filtre, même si elle a été jouée avec l'autre
  /// couleur). La première partie de la période se compare à [startRating]
  /// (classement d'avant la période) ; sans lui, elle n'a pas d'écart et
  /// n'est pas comptée.
  static RatingTrend trend(
    List<CountryGame> games,
    String timeClass,
    bool Function(CountryGame) include, {
    int? startRating,
  }) {
    final rated = _rated(games, timeClass);
    var points = 0;
    var count = 0;
    int? previous = startRating;
    for (final game in rated) {
      if (previous != null && include(game)) {
        points += game.rating! - previous;
        count++;
      }
      previous = game.rating!;
    }
    return RatingTrend(
      timeClass,
      points: points,
      games: count,
      current: rated.isEmpty ? null : rated.last.rating,
    );
  }

  /// Une courbe par cadence de [timeClasses] (dans cet ordre), en ignorant
  /// les cadences sans partie classée. [starts] : classements d'avant la
  /// période ([startingRatings]).
  static List<RatingSeries> series(
    List<CountryGame> games,
    List<String> timeClasses, {
    Map<String, RatingPoint> starts = const {},
  }) =>
      [
        for (final timeClass in timeClasses)
          if (history(games, timeClass, start: starts[timeClass]) case final points when points.isNotEmpty)
            RatingSeries(timeClass, points),
      ];
}
