import 'dart:math' as math;

import 'package:chess_stats_pwa/models/accuracy_profile.dart';
import 'package:chess_stats_pwa/services/game_phase_service.dart';
import 'package:chess_stats_pwa/services/move_classification_service.dart';
import 'package:chess_stats_pwa/services/player_profile_service.dart';
import 'package:flutter_test/flutter_test.dart';

const _move = ReplayedMove(fenBefore: '', uci: 'e2e4', legalMoves: 20, sacrifice: false);
const _forced = ReplayedMove(fenBefore: '', uci: 'e1f1', legalMoves: 1, sacrifice: false);

GameReplay _replay(List<ReplayedMove> moves) => GameReplay(List.filled(moves.length + 1, ''), moves, null);

List<PositionAnalysis> _positions(List<int> cps) => [for (final cp in cps) PositionAnalysis(cp)];

/// Un camp : [opening], [middlegame], [endgame] = (somme, nombre).
SideAccuracy _side({
  (double, int) opening = (0, 0),
  (double, int) middlegame = (0, 0),
  (double, int) endgame = (0, 0),
  double pressureSum = 0,
  int pressureCount = 0,
  bool hasClock = true,
}) =>
    SideAccuracy(
      sums: [opening.$1, middlegame.$1, endgame.$1],
      counts: [opening.$2, middlegame.$2, endgame.$2],
      pressureSum: pressureSum,
      pressureCount: pressureCount,
      hasClock: hasClock,
    );

void main() {
  group('Précision d\'un coup', () {
    test('coup parfait = 100, perte de 10 points ≈ 64, de 30 ≈ 25', () {
      expect(PlayerProfileService.moveAccuracy(0), closeTo(100, 0.01));
      expect(PlayerProfileService.moveAccuracy(10), closeTo(64, 1));
      expect(PlayerProfileService.moveAccuracy(30), closeTo(25, 1));
    });

    test('bornée entre 0 et 100, un gain compte comme un coup parfait', () {
      expect(PlayerProfileService.moveAccuracy(100), 0);
      expect(PlayerProfileService.moveAccuracy(-20), closeTo(100, 0.01));
    });
  });

  group('Précision d\'une partie', () {
    test('sépare le joueur et l\'adversaire, par phase', () {
      final accuracy = PlayerProfileService.gameAccuracy(
        _replay([_move, _move, _move, _move]),
        // Les blancs perdent 3 pions au 2e coup (demi-coup 2).
        _positions([0, 0, 0, -300, -300]),
        const GamePhases(plies: 4, developedPly: 2),
        white: true,
      );
      final player = accuracy.player;
      final opponent = accuracy.opponent;
      expect(player.counts, [1, 1, 0]);
      expect(player.sums[0], closeTo(100, 0.01));
      expect(player.sums[1], lessThan(40));
      expect(opponent.counts, [1, 1, 0]);
      expect(opponent.sums[0] + opponent.sums[1], closeTo(200, 0.01));
    });

    test('vue des noirs : le joueur est le camp noir', () {
      final accuracy = PlayerProfileService.gameAccuracy(
        _replay([_move, _move]),
        _positions([0, 300, 300]),
        null,
        white: false,
      );
      // Sans phases : tout en ouverture. Les noirs n'ont rien perdu.
      expect(accuracy.player.counts, [1, 0, 0]);
      expect(accuracy.player.sums[0], closeTo(100, 0.01));
      expect(accuracy.opponent.sums[0], greaterThan(99));
    });

    test('ignore les coups forcés', () {
      final accuracy = PlayerProfileService.gameAccuracy(
        _replay([_forced, _move]),
        _positions([0, -500, -500]),
        null,
        white: true,
      );
      expect(accuracy.player.counts, [0, 0, 0]);
      expect(accuracy.opponent.counts, [1, 0, 0]);
    });

    test('coups sous 10 % du temps de départ', () {
      final accuracy = PlayerProfileService.gameAccuracy(
        _replay([_move, _move, _move, _move]),
        _positions([0, 0, 0, 0, 0]),
        // Pendules après chaque demi-coup : les blancs à 10 s sur 180.
        const GamePhases(plies: 4, clocks: [10, 180, 10, 180]),
        white: true,
        baseTime: 180,
      );
      expect(accuracy.player.pressureCount, 2);
      expect(accuracy.player.pressured, isTrue);
      expect(accuracy.player.hasClock, isTrue);
      expect(accuracy.opponent.pressured, isFalse);
    });

    test('se relit après stockage', () {
      final accuracy = GameAccuracy(
        _side(opening: (180, 2), middlegame: (70, 1), pressureSum: 50, pressureCount: 1),
        _side(endgame: (90, 1), hasClock: false),
      );
      final read = GameAccuracy.fromJson(accuracy.toJson())!;
      expect(read.player.sums, [180, 70, 0]);
      expect(read.player.counts, [2, 1, 0]);
      expect(read.player.pressureCount, 1);
      expect(read.opponent.hasClock, isFalse);
      expect(GameAccuracy.fromJson(null), isNull);
      expect(GameAccuracy.fromJson({'p': 'x'}), isNull);
    });
  });

  group('Notes', () {
    test('moyenne des coups de toutes les parties, si assez de coups', () {
      final scores = PlayerProfileService.scores([
        _side(opening: (900, 10), middlegame: (800, 10), endgame: (80, 1)),
        _side(opening: (400, 10), middlegame: (600, 10), endgame: (90, 1)),
        for (var i = 0; i < 3; i++) _side(),
      ]);
      expect(scores[ProfileAxis.opening], 65);
      expect(scores[ProfileAxis.middlegame], 70);
      // 2 coups de finale : pas assez.
      expect(scores[ProfileAxis.endgame], isNull);
    });

    test('temps : parties sans zeitnot et précision en zeitnot', () {
      final scores = PlayerProfileService.scores([
        _side(pressureSum: 300, pressureCount: 5),
        _side(pressureSum: 200, pressureCount: 5),
        _side(),
        _side(),
        _side(hasClock: false),
        _side(hasClock: false),
      ]);
      // 4 parties avec pendule : pas assez.
      expect(scores[ProfileAxis.time], isNull);

      final timed = PlayerProfileService.scores([
        _side(pressureSum: 300, pressureCount: 5),
        _side(pressureSum: 200, pressureCount: 5),
        _side(),
        _side(),
        _side(),
      ]);
      // 3 parties sur 5 sans zeitnot (60) et précision en zeitnot 50.
      expect(timed[ProfileAxis.time], 55);
    });

    test('temps : jamais en zeitnot = 100', () {
      final scores = PlayerProfileService.scores([for (var i = 0; i < 5; i++) _side()]);
      expect(scores[ProfileAxis.time], 100);
    });

    test('point fort et point à travailler : écart avec les adversaires', () {
      final profile = PlayerProfileService.profile([
        (
          accuracy: GameAccuracy(
          _side(opening: (1800, 20), middlegame: (1400, 20), endgame: (1250, 20)),
          _side(opening: (1700, 20), middlegame: (1500, 20), endgame: (1300, 20)),
          ),
          result: 'win',
        ),
      ]);
      expect(profile.games, 1);
      expect(profile.gap(ProfileAxis.opening), closeTo(5, 0.001));
      expect(profile.gap(ProfileAxis.time), isNull);
      expect(profile.strongest, ProfileAxis.opening);
      expect(profile.weakest, ProfileAxis.middlegame);
    });

    test('écart de moins de 2 points : ni point fort ni point faible', () {
      final profile = PlayerProfileService.profile([
        (
          accuracy: GameAccuracy(
          _side(opening: (1800, 20), middlegame: (1400, 20)),
          _side(opening: (1780, 20), middlegame: (1420, 20)),
          ),
          result: 'win',
        ),
      ]);
      expect(profile.strongest, isNull);
      expect(profile.weakest, isNull);
    });

    test('meilleur partout : un point fort, rien à travailler', () {
      final profile = PlayerProfileService.profile([
        (
          accuracy: GameAccuracy(
          _side(opening: (1800, 20), middlegame: (1500, 20)),
          _side(opening: (1700, 20), middlegame: (1300, 20)),
          ),
          result: 'win',
        ),
      ]);
      expect(profile.strongest, ProfileAxis.middlegame);
      expect(profile.weakest, isNull);
    });
  });

  group('Moments décisifs', () {
    // Évaluations du point de vue des blancs, une par position.
    test('conversion et défense : position gagnante ou perdante, puis résultat', () {
      final evals = [0, 50, 500, 450, -600, -650];
      final white = PlayerProfileService.moments(evals, white: true, result: 'draw');
      expect(white.winning, isTrue);
      expect(white.converted, isFalse);
      expect(white.losing, isTrue);
      expect(white.saved, isTrue);
      final black = PlayerProfileService.moments(evals, white: false, result: 'draw');
      expect(black.winning, isTrue);
      expect(black.losing, isTrue);
      expect(PlayerProfileService.moments([0, 30, 400], white: true, result: 'win').converted, isTrue);
      expect(PlayerProfileService.moments([0, -30, -400], white: true, result: 'loss').saved, isFalse);
    });

    test('tactique : erreur de l\'adversaire punie ou non', () {
      // Les noirs (au trait en position 1) offrent 3 pions ; les blancs
      // gardent l'avantage, puis les noirs en offrent encore et les blancs
      // le rendent.
      final evals = [0, 0, 300, 300, 600, 100];
      final white = PlayerProfileService.moments(evals, white: true, result: 'win');
      expect(white.chances, 2);
      expect(white.taken, 1);
      // Les noirs n'ont eu qu'une occasion : la gaffe blanche de 600 à 100
      // n'est suivie d'aucun coup noir.
      expect(PlayerProfileService.moments(evals, white: false, result: 'loss').chances, 0);
    });

    test('gaffe : un coup du camp qui perd au moins 20 points', () {
      // Les noirs concèdent un pion (moins de 20 points) ; les blancs
      // passent ensuite de +1 à −3 (gaffe).
      final evals = [0, 0, 100, -300, -300];
      final white = PlayerProfileService.moments(evals, white: true, result: 'loss');
      expect(white.blunders, 1);
      expect(white.moves, 2);
      expect(PlayerProfileService.moments(evals, white: false, result: 'win').blunders, 0);
      // Une perte de moins de 20 points n'est pas une gaffe.
      expect(PlayerProfileService.moments([0, -50, -50], white: true, result: 'draw').blunders, 0);
    });

    test('occasion manquée : pas une gaffe', () {
      // Les noirs gaffent (0 → +5) ; les blancs rendent tout (+5 → 0).
      expect(PlayerProfileService.moments([0, 0, 500, 0], white: true, result: 'draw').blunders, 0);
      // Mais rendre plus que l'avantage reçu reste une gaffe.
      expect(PlayerProfileService.moments([0, 0, 500, -400], white: true, result: 'loss').blunders, 1);
    });

    test('gaffes : deux fois moins de gaffes = 20 points de plus', () {
      expect(PlayerProfileService.blunderScore(6, 100), closeTo(50, 0.001));
      expect(PlayerProfileService.blunderScore(3, 100), closeTo(70, 0.001));
      expect(PlayerProfileService.blunderScore(3, 200), closeTo(90, 0.001));
      expect(PlayerProfileService.blunderScore(12, 100), closeTo(30, 0.001));
      expect(PlayerProfileService.blunderScore(1, 1000), 100);
      expect(PlayerProfileService.blunderScore(0, 100), 100);
      expect(PlayerProfileService.blunderScore(48, 100), 0);
    });

    test('diagramme : une branche sans note passe entre ses voisines, pas à 0', () {
      final full = PlayerProfileService.chartValue(75);
      final scores = <double?>[75, 75, 75, 75, null, 75, 75, 75];
      final values = PlayerProfileService.chartPolygon(scores);
      expect(values[0], closeTo(full, 0.001));
      // Polygone régulier : le milieu du côté entre deux branches à 90°.
      expect(values[4], closeTo(full * math.cos(math.pi / 4), 0.001));
      expect(PlayerProfileService.chartPolygon(const [null, null, null]), [0, 0, 0]);
      // Seules deux branches voisines notées : le reste passe par le centre.
      final sparse = PlayerProfileService.chartPolygon(<double?>[75, 75, null, null, null, null, null, null]);
      expect(sparse.skip(2), everyElement(0));
    });

    test('diagramme : une branche entre deux voisines à 90° passe sur leur segment', () {
      final values = PlayerProfileService.chartPolygon(<double?>[100, null, 100, null, 100, null, 100, null]);
      expect(values[1], closeTo(100 * math.cos(math.pi / 4), 0.001));
    });

    test('gaffes : taux sur tous les coups, si assez de parties', () {
      const clean = SideMoments(moves: 100);
      const blundered = SideMoments(moves: 100, blunders: 6);
      final scores = PlayerProfileService.scores(const [], [clean, clean, blundered, blundered, clean]);
      // 12 gaffes en 500 coups = 2,4 % : un peu plus de 70 (3 %).
      expect(scores[ProfileAxis.blunderFree], closeTo(50 + 20 * math.log(6 / 2.4) / math.ln2, 0.001));
      expect(scores.blunders, 12);
      expect(scores.playedMoves, 500);
      expect(PlayerProfileService.scores(const [], [clean, clean])[ProfileAxis.blunderFree], isNull);
    });

    test('notes : parts de parties, si assez de cas', () {
      const won = SideMoments(winning: true, converted: true);
      const thrown = SideMoments(winning: true);
      final scores = PlayerProfileService.scores(const [], [won, won, won, thrown, thrown]);
      expect(scores[ProfileAxis.conversion], 60);
      expect(scores[ProfileAxis.defense], isNull);
      expect(scores[ProfileAxis.tactics], isNull);
      final tactics = PlayerProfileService.scores(const [], [const SideMoments(chances: 12, taken: 9)]);
      expect(tactics[ProfileAxis.tactics], 75);
    });

    test('profil : l\'adversaire vu de l\'autre camp, résultat inversé', () {
      final accuracy = GameAccuracy(_side(), _side(), white: true, evals: const [0, 500, 500]);
      final profile = PlayerProfileService.profile([
        for (var i = 0; i < 5; i++) (accuracy: accuracy, result: 'loss'),
      ]);
      expect(profile.player[ProfileAxis.conversion], 0);
      expect(profile.opponents[ProfileAxis.defense], 100);
    });

    test('analyse gardée sans évaluations : pas de moments décisifs', () {
      final profile = PlayerProfileService.profile([
        for (var i = 0; i < 5; i++) (accuracy: GameAccuracy(_side(), _side()), result: 'win'),
      ]);
      expect(profile.player[ProfileAxis.conversion], isNull);
    });

    test('évaluations relues après stockage', () {
      final read = GameAccuracy.fromJson(
          GameAccuracy(_side(), _side(), white: false, evals: const [0, -20, 35]).toJson())!;
      expect(read.white, isFalse);
      expect(read.evals, [0, -20, 35]);
      expect(read.complete, isTrue);
      expect(GameAccuracy.fromJson(GameAccuracy(_side(), _side()).toJson())!.complete, isFalse);
    });
  });

  group('Échelle du diagramme', () {
    test('toutes les branches : un tiers du rayon pour 0–50, 50–75 et 75–100', () {
      double value(double score) => PlayerProfileService.chartValue(score);
      expect(value(-5), 0);
      expect(value(120), closeTo(100, 0.001));
      expect(value(0), 0);
      expect(value(50), closeTo(100 / 3, 0.001));
      expect(value(75), closeTo(200 / 3, 0.001));
      expect(value(100), closeTo(100, 0.001));
      expect(value(25), closeTo(50 / 3, 0.001));
      // Au-dessus de 50, un écart compte double par rapport au dessous.
      expect(value(90) - value(80), closeTo(2 * (value(30) - value(20)), 0.001));
      expect(value(80), closeTo(73.33, 0.01));
      // Ex. d'une ouverture à 88 : bien au-delà du cercle de 75.
      expect(value(88), closeTo(84.0, 0.01));
      expect(PlayerProfileService.chartTicks.map((tick) => value(tick.toDouble())), [closeTo(100 / 3, 0.001), closeTo(200 / 3, 0.001)]);
    });
  });

  group('Comparaison par niveau', () {
    test('médiane des classements, inconnus ignorés', () {
      expect(PlayerProfileService.medianRating([]), isNull);
      expect(PlayerProfileService.medianRating([null]), isNull);
      expect(PlayerProfileService.medianRating([1600, 1400, null, 1500]), 1500);
      // Une pointe ou une chute ne déplace pas la médiane.
      expect(PlayerProfileService.medianRating([1480, 1500, 1520, 1650, 1350]), 1500);
      expect(PlayerProfileService.medianRating([1400, 1501]), 1451);
    });

    test('les composantes additionnées donnent les mêmes notes que les parties', () {
      final sides = [
        for (var i = 0; i < 6; i++)
          SideAccuracy(
            sums: [900.0 + i, 1500.0, 400.0],
            counts: [10, 20, 6],
            pressureSum: i.isEven ? 120 : 0,
            pressureCount: i.isEven ? 2 : 0,
            hasClock: i != 5,
          )
      ];
      final moments = [
        for (var i = 0; i < 6; i++)
          SideMoments(
            winning: i < 5,
            converted: i < 3,
            losing: i > 0,
            saved: i == 1,
            chances: 3,
            taken: i.isEven ? 2 : 1,
            moves: 40,
            blunders: i % 3,
          )
      ];
      final direct = PlayerProfileService.scores(sides, moments);
      final totals = ProfileTotals.of(sides, moments);
      expect(totals.timedGames, 5);
      expect(totals.pressuredGames, 3);
      final pooled = PlayerProfileService.scoresOf(totals);
      for (final axis in ProfileAxis.values) {
        expect(pooled[axis], direct[axis], reason: axis.name);
      }
      expect(direct[ProfileAxis.conversion], closeTo(60, 1e-9));
      expect(direct[ProfileAxis.time], closeTo((40 + 60) / 2, 1e-9));
    });
  });
}
