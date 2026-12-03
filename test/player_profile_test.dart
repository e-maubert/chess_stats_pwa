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
        GameAccuracy(
          _side(opening: (1800, 20), middlegame: (1400, 20), endgame: (1250, 20)),
          _side(opening: (1700, 20), middlegame: (1500, 20), endgame: (1300, 20)),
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
        GameAccuracy(
          _side(opening: (1800, 20), middlegame: (1400, 20)),
          _side(opening: (1780, 20), middlegame: (1420, 20)),
        ),
      ]);
      expect(profile.strongest, isNull);
      expect(profile.weakest, isNull);
    });

    test('meilleur partout : un point fort, rien à travailler', () {
      final profile = PlayerProfileService.profile([
        GameAccuracy(
          _side(opening: (1800, 20), middlegame: (1500, 20)),
          _side(opening: (1700, 20), middlegame: (1300, 20)),
        ),
      ]);
      expect(profile.strongest, ProfileAxis.middlegame);
      expect(profile.weakest, isNull);
    });
  });
}
