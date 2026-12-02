import 'package:chess/chess.dart' show PieceType;
import 'package:chess_stats_pwa/models/blunder.dart';
import 'package:chess_stats_pwa/models/move_quality.dart';
import 'package:chess_stats_pwa/services/blunder_service.dart';
import 'package:chess_stats_pwa/services/game_phase_service.dart';
import 'package:chess_stats_pwa/services/move_classification_service.dart';
import 'package:chess_stats_pwa/services/position_evaluator.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gaffe du coup [uci] joué depuis [fenBefore] (position obtenue
/// [fenAfter]), avec les évaluations (blancs) [cpBefore] et [cpAfter], et la
/// réponse [reply] de l'adversaire.
Blunder _blunder(
  String fenBefore,
  String fenAfter,
  String uci, {
  required bool white,
  int cpBefore = 0,
  bool mateBefore = false,
  required int cpAfter,
  bool mateAfter = false,
  String? best,
  required String reply,
  GamePhases? phases,
  int ply = 20,
}) =>
    BlunderService.describe(
      fenBefore: fenBefore,
      fenAfter: fenAfter,
      ply: ply,
      uci: uci,
      before: PositionAnalysis(cpBefore, bestUci: best, mate: mateBefore),
      after: PositionAnalysis(cpAfter, bestUci: reply, mate: mateAfter),
      white: white,
      phases: phases,
    );

void main() {
  group('Ce que coûte la gaffe et comment elle est punie', () {
    test('dame laissée en prise', () {
      final blunder = _blunder(
        'rnbqkbnr/pppp1ppp/8/4p3/4P3/5Q2/PPPP1PPP/RNB1KBNR w KQkq - 0 3',
        'rnbqkbnr/pppp1ppp/5Q2/4p3/4P3/8/PPPP1PPP/RNB1KBNR b KQkq - 1 3',
        'f3f6',
        white: true,
        cpBefore: 30,
        cpAfter: -900,
        reply: 'g8f6',
      );
      expect(blunder.cost, BlunderCost.queen);
      expect(blunder.motif, BlunderMotif.hangingPiece);
      expect(blunder.replyUci, 'g8f6');
    });

    test('score plafonné à -10 pions sans mat : pièce perdue, pas « mat subi »', () {
      final blunder = _blunder(
        'rnbqkbnr/pppp1ppp/8/4p3/4P3/5Q2/PPPP1PPP/RNB1KBNR w KQkq - 0 3',
        'rnbqkbnr/pppp1ppp/5Q2/4p3/4P3/8/PPPP1PPP/RNB1KBNR b KQkq - 1 3',
        'f3f6',
        white: true,
        cpBefore: PositionEval.mateCp,
        cpAfter: -PositionEval.mateCp,
        reply: 'g8f6',
      );
      expect(blunder.cost, BlunderCost.queen);
    });

    test('fourchette du cavalier : roi et tour', () {
      final blunder = _blunder(
        '4k3/8/8/1N6/8/8/r7/4K3 b - - 0 1',
        'r3k3/8/8/1N6/8/8/8/4K3 w - - 1 2',
        'a2a8',
        white: false,
        cpAfter: 500,
        reply: 'b5c7',
      );
      expect(blunder.motif, BlunderMotif.fork);
      expect(blunder.cost, BlunderCost.rook);
    });

    test('fourchette sans échec : la deuxième pièce est perdue', () {
      expect(BlunderService.forkLoss([PieceType.QUEEN, PieceType.ROOK]), PieceType.ROOK);
      expect(BlunderService.forkLoss([PieceType.KING, PieceType.QUEEN, PieceType.ROOK]), PieceType.QUEEN);
      expect(BlunderService.forkLoss([PieceType.ROOK, PieceType.PAWN]), isNull);
    });

    test('mat du couloir', () {
      final blunder = _blunder(
        '3r2k1/5ppp/8/8/8/8/5PPP/4R1K1 b - - 0 1',
        '6k1/5ppp/8/8/8/8/3r1PPP/4R1K1 w - - 1 2',
        'd8d2',
        white: false,
        cpAfter: PositionEval.mateCp,
        mateAfter: true,
        reply: 'e1e8',
      );
      expect(blunder.cost, BlunderCost.mateAllowed);
      expect(blunder.motif, BlunderMotif.backRankMate);
    });

    test('mat sur la dernière rangée sans pions devant le roi : pas « mat du couloir »', () {
      // Roi g8 sans pions, dame en h8 protégée par le fou b2.
      final blunder = _blunder(
        '6k1/8/6K1/8/8/8/1B6/r6Q b - - 0 1',
        '6k1/8/6K1/8/8/8/1B6/7r w - - 0 2',
        'a1h1',
        white: false,
        cpAfter: PositionEval.mateCp,
        mateAfter: true,
        reply: 'h1h8',
      );
      expect(blunder.cost, BlunderCost.mateAllowed);
      expect(blunder.motif, isNot(BlunderMotif.backRankMate));
    });

    test('mauvais échange : fou contre pion défendu', () {
      final blunder = _blunder(
        '4k3/8/4p3/3p4/8/1B6/8/4K3 w - - 0 1',
        '4k3/8/4p3/3B4/8/8/8/4K3 b - - 0 1',
        'b3d5',
        white: true,
        cpAfter: -250,
        reply: 'e6d5',
      );
      expect(blunder.cost, BlunderCost.badTrade);
      expect(blunder.motif, isNull);
    });

    test('mat manqué, promotion manquée, sinon « autre »', () {
      const fen = '4k3/P7/8/8/8/8/8/4K3 w - - 0 1';
      const after = '4k3/P7/8/8/8/8/4K3/8 b - - 1 1';
      expect(
        _blunder(fen, after, 'e1e2',
                white: true, cpBefore: PositionEval.mateCp, mateBefore: true, cpAfter: 0, reply: 'e8d7')
            .cost,
        BlunderCost.mateMissed,
      );
      expect(
        _blunder(fen, after, 'e1e2', white: true, cpBefore: 900, best: 'a7a8q', cpAfter: 0, reply: 'e8d7').cost,
        BlunderCost.promotionMissed,
      );
      expect(
          _blunder(fen, after, 'e1e2', white: true, cpBefore: 900, cpAfter: 0, reply: 'e8d7').cost, BlunderCost.other);
    });
  });

  group('Moment de la gaffe', () {
    test('partie gagnée lâchée', () {
      const fen = '4k3/P7/8/8/8/8/8/4K3 w - - 0 1';
      const after = '4k3/P7/8/8/8/8/4K3/8 b - - 1 1';
      expect(_blunder(fen, after, 'e1e2', white: true, cpBefore: 500, cpAfter: 0, reply: 'e8d7').thrownWin, isTrue);
      expect(_blunder(fen, after, 'e1e2', white: true, cpBefore: 100, cpAfter: -400, reply: 'e8d7').thrownWin, isFalse);
    });

    test('phase et pendule', () {
      const phases = GamePhases(plies: 60, developedPly: 16, endgamePly: 40, clocks: [180, 179, 170, 160]);
      expect(BlunderService.phaseAt(10, phases), GamePhase.opening);
      expect(BlunderService.phaseAt(16, phases), GamePhase.middlegame);
      expect(BlunderService.phaseAt(45, phases), GamePhase.endgame);
      expect(BlunderService.phaseAt(45, null), GamePhase.opening);
      final blunder = _blunder(
        '4k3/P7/8/8/8/8/8/4K3 w - - 0 1',
        '4k3/P7/8/8/8/8/4K3/8 b - - 1 1',
        'e1e2',
        white: true,
        cpAfter: -400,
        reply: 'e8d7',
        phases: phases,
        ply: 2,
      );
      // Temps dont il disposait : sa pendule après son coup précédent.
      expect(blunder.clock, 180);
      expect(BlunderService.clockBefore(3, phases), 179);
      expect(BlunderService.clockBefore(0, phases), 180);
      expect(BlunderService.clockBefore(9, phases), isNull);
    });
  });

  test('gaffes d\'une partie rejouée : seulement les coups classés « Gaffe »', () {
    final replay = MoveClassificationService.replay('1. e4 1... e5 2. Qf3 2... Nc6 3. Qf6 3... Nxf6')!;
    final positions = [
      for (var i = 0; i < replay.fens.length; i++) const PositionAnalysis(30),
    ];
    positions[5] = const PositionAnalysis(-900, bestUci: 'g8f6');
    final blunders = BlunderService.find(
      replay,
      positions,
      [MoveQuality.theory, MoveQuality.mistake, MoveQuality.blunder],
      white: true,
    );
    expect(blunders.length, 1);
    expect(blunders.single.ply, 4);
    expect(blunders.single.uci, 'f3f6');
    expect(blunders.single.cost, BlunderCost.queen);
  });

  test('enregistrement relu à l\'identique', () {
    const blunder = Blunder(
      fen: 'f',
      ply: 3,
      uci: 'e2e4',
      bestUci: 'd2d4',
      replyUci: 'e7e5',
      cost: BlunderCost.rook,
      motif: BlunderMotif.fork,
      phase: GamePhase.endgame,
      clock: 12.5,
      thrownWin: true,
    );
    final read = Blunder.fromJson(blunder.toJson())!;
    expect(read.toJson(), blunder.toJson());
    expect(Blunder.fromJson({'cost': 'inconnu'}), isNull);
  });
}
