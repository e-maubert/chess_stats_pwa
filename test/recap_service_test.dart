import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/services/recap_service.dart';
import 'package:flutter_test/flutter_test.dart';

CountryGame g(
  String result, {
  int day = 1,
  int hour = 12,
  String timeClass = 'blitz',
  String opening = 'Italian-Game',
  String opponent = 'x',
  String? lossCause,
  int? rating,
  int? opponentRating,
  bool rated = true,
  String color = 'white',
  List<String>? moves,
  String? url,
  Duration? length,
}) =>
    CountryGame(
      opponent: opponent,
      timeClass: timeClass,
      result: result,
      playerColor: color,
      opening: opening,
      openingMoves: moves,
      url: url,
      lossCause: result == 'loss' ? (lossCause ?? 'resigned') : null,
      rating: rating,
      opponentRating: opponentRating,
      rated: rated,
      endTime: DateTime.utc(2026, 11, day, hour),
      startTime: length == null ? null : DateTime.utc(2026, 11, day, hour).subtract(length),
    );

int? utcHour(CountryGame game) => game.endTime?.toUtc().hour;
DateTime? utcDay(CountryGame game) {
  final end = game.endTime!.toUtc();
  return DateTime.utc(end.year, end.month, end.day);
}

PlayerRecap? build(List<CountryGame> games) => RecapService.build(games, hourOf: utcHour, dayOf: utcDay);

void main() {
  test('aucune partie : pas de bilan', () {
    expect(build(const []), isNull);
  });

  test('bilan global : parties, résultats et score', () {
    final recap = build([g('win'), g('win'), g('draw'), g('loss')])!;
    expect(recap.games, 4);
    expect((recap.wins, recap.draws, recap.losses), (2, 1, 1));
    expect(recap.score, 0.625);
    expect(recap.winRate, 0.5);
  });

  test('cadence favorite, classement de cette cadence seulement', () {
    final recap = build([
      g('win', day: 1, timeClass: 'blitz', rating: 1500),
      g('loss', day: 2, timeClass: 'blitz', rating: 1490),
      g('win', day: 3, timeClass: 'blitz', rating: 1560),
      g('win', day: 4, timeClass: 'blitz', rating: 1530),
      g('win', day: 5, timeClass: 'bullet', rating: 2000),
      // Partie non classée : ignorée pour le classement.
      g('win', day: 6, timeClass: 'blitz', rating: 1700, rated: false),
    ])!;
    expect(recap.favoriteTimeClass, 'blitz');
    expect(recap.favoriteTimeClassGames, 5);
    expect(recap.ratingChange, 30);
    expect(recap.peakRating, 1560);
  });

  test('plus longue série de victoires, dans l\'ordre chronologique', () {
    final recap = build([
      g('win', day: 5),
      g('win', day: 1),
      g('loss', day: 2),
      g('win', day: 3),
      g('win', day: 4),
      g('draw', day: 6),
    ])!;
    expect(recap.longestWinStreak, 3);
  });

  test('ouverture favorite et ouverture la plus réussie (assez jouée, différente)', () {
    final recap = build([
      for (var i = 0; i < 6; i++) g(i < 3 ? 'win' : 'loss', opening: 'Sicilian-Defense-Najdorf'),
      for (var i = 0; i < 5; i++) g(i < 4 ? 'win' : 'draw', opening: 'Italian-Game'),
      // Très réussie mais pas assez jouée.
      for (var i = 0; i < 2; i++) g('win', opening: 'French-Defense'),
      for (var i = 0; i < 9; i++) g('loss', opening: 'Unknown-Opening'),
    ])!;
    expect(recap.favoriteWhite!.family, 'Sicilian-Defense');
    expect(recap.favoriteWhite!.games, 6);
    expect(recap.favoriteWhite!.winRate, 0.5);
    expect(recap.bestOpening!.family, 'Italian-Game');
    expect(recap.bestOpening!.color, 'white');
    expect(recap.bestOpening!.winRate, 0.8);
  });

  test('ouverture fétiche par couleur ; couleur peu jouée : pas d\'ouverture', () {
    final recap = build([
      for (var i = 0; i < 4; i++) g('win', opening: 'Italian-Game'),
      for (var i = 0; i < 3; i++) g('loss', opening: 'Sicilian-Defense', color: 'black'),
      g('win', opening: 'French-Defense', color: 'black'),
    ])!;
    expect(recap.favoriteWhite!.family, 'Italian-Game');
    expect(recap.favoriteBlack!.family, 'Sicilian-Defense');
    expect(recap.favoriteBlack!.color, 'black');
    expect(recap.favoriteBlack!.winRate, 0);

    // Moins de RecapService.minFavoriteGames parties avec une couleur.
    final few = build([
      for (var i = 0; i < 4; i++) g('win', opening: 'Italian-Game'),
      for (var i = 0; i < 2; i++) g('win', opening: 'Sicilian-Defense', color: 'black'),
    ])!;
    expect(few.favoriteWhite, isNotNull);
    expect(few.favoriteBlack, isNull);
    expect(build([g('win'), g('win', color: 'black')])!.favoriteWhite, isNull);
  });

  test('même famille, deux couleurs : chiffres séparés', () {
    final recap = build([
      for (var i = 0; i < 5; i++) g('win', opening: 'Sicilian-Defense'),
      for (var i = 0; i < 5; i++) g('loss', opening: 'Sicilian-Defense', color: 'black'),
    ])!;
    expect(recap.favoriteWhite!.winRate, 1);
    expect(recap.favoriteBlack!.winRate, 0);
    // Les deux couples sont les fétiches de leur couleur : pas d'arme
    // secrète ; le point faible est la Sicilienne avec les noirs.
    expect(recap.bestOpening, isNull);
    expect(recap.weakOpening!.family, 'Sicilian-Defense');
    expect(recap.weakOpening!.color, 'black');
  });

  test('suite la plus jouée, montrée sur l\'échiquier', () {
    final recap = build([
      g('win', moves: ['e4', 'c5', 'Nf3', 'd6', 'd4']),
      g('win', moves: ['e4', 'c5', 'Nf3', 'd6', 'd4']),
      g('win', moves: ['e4', 'c5', 'Nf3', 'Nc6', 'd4']),
      g('win', moves: ['e4', 'c5', 'Nc3']),
      g('win'),
    ])!;
    // 1.e4 c5 : 4 parties sur 4 ; 2.Cf3 : 3 sur 4 ; 2…d6 : 2 sur 4 (la
    // moitié, gardé) ; 3.d4 : 2 sur 4.
    expect(recap.favoriteWhite!.line, ['e4', 'c5', 'Nf3', 'd6', 'd4']);
    expect(RecapService.commonLine([g('win', moves: ['d4']), g('win', moves: ['e4'])]), isEmpty);
    // Suivie par 2 parties sur 8 (un quart) : gardée ; 2 sur 9 : non.
    final spread = [
      for (final reply in ['e5', 'e5', 'c5', 'Nf6', 'e6', 'g6', 'c6', 'f5']) g('win', moves: ['c4', reply]),
    ];
    expect(RecapService.commonLine(spread), ['c4', 'e5']);
    expect(RecapService.commonLine([...spread, g('win', moves: ['c4', 'b6'])]), ['c4']);
    expect(RecapService.commonLine([g('win')]), isEmpty);
    expect(RecapService.commonLine([for (var i = 0; i < 3; i++) g('win', moves: List.filled(20, 'x'))], maxPlies: 4),
        hasLength(4));
  });

  test('pas d\'ouverture « la plus réussie » si c\'est la favorite', () {
    final recap = build([for (var i = 0; i < 6; i++) g('win', opening: 'Italian-Game')])!;
    expect(recap.favoriteWhite!.family, 'Italian-Game');
    expect(recap.bestOpening, isNull);
  });

  test('heure favorite et jour le plus chargé', () {
    final recap = build([
      g('win', day: 1, hour: 21),
      g('win', day: 2, hour: 21),
      g('win', day: 2, hour: 9),
      g('win', day: 2, hour: 10),
    ])!;
    expect(recap.favoriteHour, 21);
    expect(recap.busiestDay, DateTime.utc(2026, 11, 2));
    expect(recap.busiestDayGames, 3);
  });

  test('adversaire le plus affronté (casse ignorée), au moins deux parties', () {
    final recap = build([
      g('win', opponent: 'Alice'),
      g('loss', opponent: 'alice'),
      g('draw', opponent: 'ALICE'),
      g('win', opponent: 'Bob'),
      g('win', opponent: 'Bob'),
    ])!;
    expect(recap.topOpponent!.name, 'Alice');
    expect((recap.topOpponent!.wins, recap.topOpponent!.draws, recap.topOpponent!.losses), (1, 1, 1));

    expect(build([g('win', opponent: 'a'), g('win', opponent: 'b')])!.topOpponent, isNull);
  });

  test('adversaire le plus fréquent : score et verdict, même sur 2 parties', () {
    const twoWins = OpponentRecord(name: 'a', wins: 2);
    expect((twoWins.points, twoWins.opponentPoints), (2.0, 0.0));
    expect(twoWins.verdict, RivalVerdict.dominating);
    expect(const OpponentRecord(name: 'a', wins: 1, losses: 1).verdict, RivalVerdict.even);
    expect(const OpponentRecord(name: 'a', draws: 2).verdict, RivalVerdict.even);
    expect(const OpponentRecord(name: 'a', draws: 1, losses: 1).verdict, RivalVerdict.nemesis);
    expect(const OpponentRecord(name: 'a', wins: 6, draws: 1, losses: 4).verdict, RivalVerdict.ahead);
    expect(const OpponentRecord(name: 'a', wins: 2, losses: 3).verdict, RivalVerdict.behind);
    expect(OpponentRecord.formatPoints(6.5), '6½');
    expect(OpponentRecord.formatPoints(0.5), '½');
    expect(OpponentRecord.formatPoints(0), '0');
  });

  test('point faible : ouverture assez jouée la moins réussie', () {
    final recap = build([
      for (var i = 0; i < 8; i++) g(i < 6 ? 'win' : 'loss', opening: 'Sicilian-Defense'),
      for (var i = 0; i < 5; i++) g(i < 1 ? 'win' : 'loss', opening: 'French-Defense'),
      for (var i = 0; i < 5; i++) g(i < 3 ? 'win' : 'loss', opening: 'Italian-Game'),
      // Pire encore, mais pas assez jouée.
      for (var i = 0; i < 3; i++) g('loss', opening: 'Scandinavian-Defense'),
    ])!;
    expect(recap.weakOpening!.family, 'French-Defense');
    expect(recap.weakOpening!.games, 5);
    expect(recap.weakOpening!.winRate, 0.2);
  });

  test('pas de point faible avec moins de deux ouvertures assez jouées', () {
    final recap = build([for (var i = 0; i < 6; i++) g('loss', opening: 'Italian-Game')])!;
    expect(recap.weakOpening, isNull);
  });

  test("ambiance de l'heure : un créneau par phrase", () {
    expect([for (var h = 0; h < 24; h++) RecapService.hourMood(h).name], [
      for (var h = 0; h < 5; h++) 'nightOwl',
      for (var h = 5; h < 9; h++) 'earlyBird',
      for (var h = 9; h < 12; h++) 'morning',
      for (var h = 12; h < 14; h++) 'lunch',
      for (var h = 14; h < 18; h++) 'afternoon',
      for (var h = 18; h < 22; h++) 'evening',
      for (var h = 22; h < 24; h++) 'nightOwl',
    ]);
  });

  test('ambiance du nombre de parties, aux limites', () {
    expect(RecapService.volumeMood(9), VolumeMood.casual);
    expect(RecapService.volumeMood(10), VolumeMood.regular);
    expect(RecapService.volumeMood(49), VolumeMood.regular);
    expect(RecapService.volumeMood(50), VolumeMood.everyDay);
    expect(RecapService.volumeMood(200), VolumeMood.enthusiast);
    expect(RecapService.volumeMood(500), VolumeMood.nonStop);
    expect(RecapService.perWeek(30, 30), 7);
    expect(RecapService.perDay(240, 30), 8);
  });

  test("ambiance du score, d'après le pourcentage arrondi affiché", () {
    expect(RecapService.scoreMood(0.70), ScoreMood.dominant);
    expect(RecapService.scoreMood(0.696), ScoreMood.dominant);
    expect(RecapService.scoreMood(0.55), ScoreMood.winning);
    expect(RecapService.scoreMood(0.5), ScoreMood.balanced);
    expect(RecapService.scoreMood(0.44), ScoreMood.tough);
    expect(RecapService.scoreMood(0.2), ScoreMood.learning);
  });

  test('pastille de la part de victoires : verte, grise ou rouge', () {
    expect(RecapService.winRateTone(0.8), RateTone.good);
    expect(RecapService.winRateTone(0.546), RateTone.good); // affiché 55 %
    expect(RecapService.winRateTone(0.5), RateTone.neutral);
    expect(RecapService.winRateTone(0.45), RateTone.neutral);
    expect(RecapService.winRateTone(0.44), RateTone.bad);
  });

  test('courbe du classement : dernier classement de chaque journée, cadence favorite', () {
    final recap = build([
      g('win', day: 1, hour: 9, rating: 1500),
      g('win', day: 1, hour: 20, rating: 1512),
      g('loss', day: 3, rating: 1504),
      g('win', day: 4, rating: 1520),
      // Autre cadence et partie non classée : ignorées.
      g('win', day: 2, timeClass: 'bullet', rating: 2000),
      g('win', day: 5, rating: 1700, rated: false),
    ])!;
    expect(recap.ratingCurve.map((p) => p.rating), [1512, 1504, 1520]);
    expect(recap.peakRating, 1520);
    expect(recap.ratingCurve.first.day, DateTime.utc(2026, 11, 1));
    expect(recap.hasRatingCurve, isTrue);

    // Une seule journée : pas de courbe.
    expect(build([g('win', rating: 1500), g('win', rating: 1508)])!.hasRatingCurve, isFalse);
  });

  test('niveau des adversaires dans la cadence favorite', () {
    final recap = build([
      g('win', opponentRating: 1200, rated: false),
      g('loss', opponentRating: 1301, rated: false),
      g('win', timeClass: 'bullet', opponentRating: 2500, rated: false),
      g('win', rated: false),
    ])!;
    expect(recap.opponentAverage, 1251);
    expect(recap.strongestOpponent, 1301);
    expect(recap.hasRatingCurve, isFalse);
    expect(build([g('win')])!.opponentAverage, isNull);
  });

  test('série de victoires : dates, en cours, points gagnés dans une seule cadence', () {
    final recap = build([
      g('loss', day: 1, rating: 1500),
      g('win', day: 2, rating: 1508),
      g('win', day: 2, hour: 15, rating: 1516),
      g('win', day: 4, rating: 1523),
    ])!;
    expect(recap.longestWinStreak, 3);
    expect(recap.winStreak!.start, DateTime.utc(2026, 11, 2));
    expect(recap.winStreak!.end, DateTime.utc(2026, 11, 4));
    expect(recap.winStreak!.ongoing, isTrue);
    expect(recap.winStreak!.ratingGain, 23);

    // Série terminée, mêlant deux cadences : pas de points gagnés.
    final mixed = build([
      g('win', day: 1, rating: 1500),
      g('win', day: 2, timeClass: 'bullet', rating: 1400),
      g('loss', day: 3, rating: 1490),
    ])!;
    expect(mixed.winStreak!.ongoing, isFalse);
    expect(mixed.winStreak!.ratingGain, isNull);
    expect(build([g('loss')])!.winStreak, isNull);
  });

  test('plus belle victoire : le plus grand écart au-dessus du joueur', () {
    final recap = build([
      g('win', day: 1, rating: 1500, opponentRating: 1650, opponent: 'Fort'),
      // Mieux classé mais dans une cadence où le joueur l'est aussi : écart moindre.
      g('win', day: 2, timeClass: 'bullet', rating: 1900, opponentRating: 1950, opponent: 'Bullet'),
      g('loss', day: 3, rating: 1500, opponentRating: 2200, opponent: 'Perdu'),
    ])!;
    expect(recap.bestWin!.opponent, 'Fort');
    expect(recap.bestWin!.gap, 150);
    expect(recap.bestWin!.timeClass, 'blitz');

    // Aucune victoire contre plus fort : l'adversaire le mieux classé, sans écart.
    final below = build([
      g('win', day: 1, rating: 1500, opponentRating: 1300, opponent: 'A'),
      g('win', day: 2, rating: 1500, opponentRating: 1450, opponent: 'B'),
    ])!;
    expect(below.bestWin!.opponent, 'B');
    expect(below.bestWin!.gap, isNull);
    expect(build([g('loss', opponentRating: 1500)])!.bestWin, isNull);
  });

  test('plus belle victoire : lien vers la partie seulement sur chess.com', () {
    String? urlOf(String? url) => build([g('win', opponentRating: 1500, url: url)])!.bestWin!.url;
    expect(urlOf('https://www.chess.com/game/live/123'), 'https://www.chess.com/game/live/123');
    expect(urlOf('https://evil.example/chess.com'), isNull);
    expect(urlOf('javascript:alert(1)'), isNull);
    expect(urlOf(null), isNull);
  });

  test('paliers de série : palier atteint et palier suivant à portée', () {
    expect(StreakTiers.of(1), -1);
    expect(StreakTiers.of(2), 0);
    expect(StreakTiers.of(4), 1);
    expect(StreakTiers.of(13), 4);
    expect(StreakTiers.of(31), StreakTiers.thresholds.length - 1);
    // 13 → 15 : à 2 victoires, mentionné ; 10 → 15 : trop loin.
    expect(StreakTiers.nextWithinReach(13), 5);
    expect(StreakTiers.nextWithinReach(10), isNull);
    expect(StreakTiers.nextWithinReach(25), isNull);
  });

  test('activité : calendrier des 30 jours, jours actifs, plus longue suite', () {
    final recap = RecapService.build([
      g('win', day: 28),
      g('win', day: 28),
      g('loss', day: 27),
      g('win', day: 26),
      g('win', day: 20),
    ], hourOf: utcHour, dayOf: utcDay, today: DateTime(2026, 11, 29))!;
    expect(recap.dailyGames, hasLength(30));
    // Du plus ancien (31 octobre) au 29 novembre.
    expect(recap.dailyGames.sublist(25), [0, 1, 1, 2, 0]);
    expect(recap.dailyGames[20], 1);
    expect(recap.activeDays, 4);
    expect(recap.longestActiveRun, 3);
    expect(recap.lastDay, DateTime(2026, 11, 29));
  });

  test('temps de jeu : parties en direct seulement, durées aberrantes écartées', () {
    final recap = build([
      g('win', length: const Duration(minutes: 10)),
      g('win', length: const Duration(minutes: 5)),
      g('win', timeClass: 'daily', length: const Duration(days: 2)),
      g('win', length: const Duration(hours: 9)),
      g('win'),
    ])!;
    expect(recap.playTime, const Duration(minutes: 15));
  });

  test('heures : meilleure heure et heure à éviter, seulement si assez de parties', () {
    final recap = build([
      for (var i = 0; i < 5; i++) g('win', day: i + 1, hour: 18),
      for (var i = 0; i < 4; i++) g('loss', day: i + 1, hour: 2),
      g('win', day: 6, hour: 2),
      // Trop peu de parties à 10 h pour juger.
      g('loss', day: 7, hour: 10),
    ])!;
    expect(recap.hours, hasLength(24));
    expect(recap.hours[18].games, 5);
    expect(recap.bestHour!.hour, 18);
    expect(recap.worstHour!.hour, 2);

    // Une seule heure assez jouée : pas d'heure à éviter.
    final single = build([for (var i = 0; i < 5; i++) g('win', day: i + 1, hour: 18)])!;
    expect(single.bestHour!.hour, 18);
    expect(single.worstHour, isNull);

    // Toutes les heures sous 50 % : pas de « meilleure heure ».
    final losing = build([for (var i = 0; i < 5; i++) g('loss', day: i + 1, hour: 9)])!;
    expect(losing.bestHour, isNull);

    // Une heure à 5 parties sur 200 (moins de 3 %) n'est pas jugée.
    final busy = build([
      for (var i = 0; i < 195; i++) g(i.isEven ? 'win' : 'loss', day: i % 28 + 1, hour: 20),
      for (var i = 0; i < 5; i++) g('win', day: i + 1, hour: 3),
    ])!;
    expect(busy.bestHour!.hour, 20);
  });

  test('jour de la semaine préféré', () {
    // 2, 9 et 16 novembre 2026 : des lundis ; le 3 : un mardi.
    final recap = build([g('win', day: 2), g('win', day: 9), g('win', day: 16), g('win', day: 3)])!;
    expect(recap.favoriteWeekday, DateTime.monday);
  });
}
