import 'package:chess_stats_pwa/models/move_quality.dart';
import 'package:chess_stats_pwa/services/chess_engine.dart';
import 'package:chess_stats_pwa/services/game_move_analyzer.dart';
import 'package:chess_stats_pwa/services/move_classification_service.dart';
import 'package:chess_stats_pwa/services/position_evaluator.dart';
import 'package:flutter_test/flutter_test.dart';

const _move = ReplayedMove(fenBefore: '', uci: 'e2e4', legalMoves: 20, sacrifice: false);

MoveQuality? _classify(
  int before,
  int after, {
  String? best = 'd2d4',
  int? second,
  int? beforeOpponent,
  bool white = true,
  bool book = false,
  ReplayedMove move = _move,
}) =>
    MoveClassificationService.classify(
      before: PositionAnalysis(before, bestUci: best, secondCp: second),
      after: PositionAnalysis(after, book: book),
      beforeOpponent: beforeOpponent == null ? null : PositionAnalysis(beforeOpponent),
      white: white,
      move: move,
    );

class _FakeBook implements PositionEvaluator {
  final int knownPositions;
  int calls = 0;
  _FakeBook(this.knownPositions);

  @override
  Future<PositionEval?> evaluate(String fen) async => calls++ < knownPositions ? const PositionEval(20, null) : null;
}

class _FakeChannel implements UciChannel {
  final List<String> sent = [];
  final _lines = <void Function(String)>[];
  final List<String> Function(String command) reply;

  _FakeChannel(this.reply);

  @override
  Stream<String> get lines => Stream.multi((controller) => _lines.add(controller.add));

  @override
  void send(String command) {
    sent.add(command);
    final answers = reply(command);
    Future(() {
      for (final line in answers) {
        for (final listener in _lines) {
          listener(line);
        }
      }
    });
  }

  @override
  void close() {}
}

void main() {
  group('winPercent', () {
    test('50 % à égalité, symétrique', () {
      expect(MoveClassificationService.winPercent(0), 50);
      expect(MoveClassificationService.winPercent(300) + MoveClassificationService.winPercent(-300), closeTo(100, 1e-9));
      expect(MoveClassificationService.winPercent(1000), greaterThan(97));
    });
  });

  group('classify', () {
    test('meilleur coup = Parfait', () {
      expect(_classify(30, 25, best: 'e2e4'), MoveQuality.perfect);
    });

    test('pertes croissantes : Très bon → Gaffe', () {
      expect(_classify(0, -15), MoveQuality.veryGood);
      expect(_classify(0, -40), MoveQuality.decent);
      expect(_classify(0, -80), MoveQuality.imprecise);
      expect(_classify(0, -180), MoveQuality.mistake);
      expect(_classify(0, -500), MoveQuality.blunder);
    });

    test('point de vue des noirs', () {
      expect(_classify(0, 500, white: false), MoveQuality.blunder);
      expect(_classify(0, -10, white: false), MoveQuality.perfect);
    });

    test('Théorie sauf vraie faute', () {
      expect(_classify(20, 30, book: true), MoveQuality.theory);
      expect(_classify(20, -400, book: true), MoveQuality.blunder);
    });

    test('Seul coup, et Remarquable s il punit une erreur', () {
      expect(_classify(0, 0, best: 'e2e4', second: -400), MoveQuality.onlyMove);
      expect(_classify(400, 400, best: 'e2e4', second: -100, beforeOpponent: 0), MoveQuality.great);
    });

    test('Occasion manquée : rend l avantage offert', () {
      // L'adversaire passe de 0 à +400 pour nous ; on revient à +20.
      expect(_classify(400, 20, beforeOpponent: 0), MoveQuality.miss);
      // On fait pire qu'avant son erreur : vraie gaffe.
      expect(_classify(400, -400, beforeOpponent: 0), MoveQuality.blunder);
    });

    test('Génial : sacrifice qui reste le meilleur coup', () {
      const sacrifice = ReplayedMove(fenBefore: '', uci: 'e2e4', legalMoves: 30, sacrifice: true);
      expect(_classify(50, 60, best: 'e2e4', move: sacrifice), MoveQuality.genius);
      // Déjà gagné : simple Parfait.
      expect(_classify(900, 900, best: 'e2e4', move: sacrifice), MoveQuality.perfect);
    });

    test('coup forcé non classé', () {
      const forced = ReplayedMove(fenBefore: '', uci: 'e1f1', legalMoves: 1, sacrifice: false);
      expect(_classify(0, -500, move: forced), isNull);
    });

    test('roque noté « le roi prend sa tour »', () {
      const castle = ReplayedMove(fenBefore: '', uci: 'e1g1', legalMoves: 30, sacrifice: false);
      expect(_classify(0, -30, best: 'e1h1', move: castle), MoveQuality.perfect);
    });
  });

  group('replay', () {
    test('mat du berger : positions, coups et fin', () {
      final replay = MoveClassificationService.replay('1. e4 1... e5 2. Bc4 2... Nc6 3. Qh5 3... Nf6 4. Qxf7# 1-0')!;
      expect(replay.moves.length, 7);
      expect(replay.fens.length, 8);
      expect(replay.moves.first.uci, 'e2e4');
      expect(replay.moves.first.legalMoves, 20);
      expect(replay.finalCp, PositionEval.mateCp);
    });

    test('sacrifice repéré', () {
      final replay = MoveClassificationService.replay('1. e4 1... e5 2. Nf3 2... Nc6 3. Bc4 3... Nf6 4. Bxf7+ 4... Kxf7')!;
      expect(replay.moves[6].sacrifice, isTrue);
      expect(replay.moves[2].sacrifice, isFalse);
      expect(replay.finalCp, isNull);
    });

    test('coups chess.com avec pendules', () {
      final replay = MoveClassificationService.replay(
        '1. d4 {[%clk 0:02:59.9]} 1... d5 {[%clk 0:02:59.1]} 2. c4 {[%clk 0:02:58]} 1/2-1/2',
      )!;
      expect(replay.moves.map((m) => m.uci), ['d2d4', 'd7d5', 'c2c4']);
    });
  });

  group('GameMoveAnalyzer', () {
    test('base d ouvertures puis moteur, coups du joueur seulement', () async {
      final engineCalls = <String>[];
      final analyzer = GameMoveAnalyzer.withFunction(
        (fen) async {
          engineCalls.add(fen);
          return const PositionAnalysis(20, bestUci: 'a1a1');
        },
        book: _FakeBook(3),
      );
      final counts = (await analyzer.analyse('1. e4 1... e5 2. Nf3 2... Nc6 3. Bb5 3... a6', white: true))?.counts;
      // Positions 0 à 2 connues de la base (e4 = théorie), puis le moteur.
      expect(engineCalls.length, 4);
      expect(counts![MoveQuality.theory], 1);
      expect(counts.total, 3);
    });
  });

  group('ChessEngine', () {
    test('parseInfo', () {
      expect(ChessEngine.parseInfo('info depth 12 multipv 2 score cp -35 nodes 10 pv e7e5 g1f3'),
          (multipv: 2, cp: -35, mate: false, move: 'e7e5'));
      expect(ChessEngine.parseInfo('info depth 5 score mate -3 pv h7h6')?.cp, -PositionEval.mateCp);
      expect(ChessEngine.parseInfo('info depth 5 score mate -3 pv h7h6')?.mate, isTrue);
      expect(ChessEngine.parseInfo('info depth 9 score cp 1500 pv h7h6'), (multipv: 1, cp: PositionEval.mateCp, mate: false, move: 'h7h6'));
      expect(ChessEngine.parseInfo('info depth 5 score cp 10 lowerbound pv e2e4'), isNull);
      expect(ChessEngine.parseInfo('info string NNUE enabled'), isNull);
    });

    test('analyse : score converti pour les blancs, 2e coup', () async {
      final channel = _FakeChannel((command) => switch (command) {
            'uci' => ['id name Stockfish', 'uciok'],
            'isready' => ['readyok'],
            final go when go.startsWith('go') => [
                'info depth 10 multipv 1 score cp 50 pv e7e5',
                'info depth 10 multipv 2 score cp -120 pv a7a5',
                'bestmove e7e5 ponder g1f3',
              ],
            _ => const [],
          });
      final engine = ChessEngine(open: () => channel);
      final result = await engine.analyse('rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1');
      expect(result!.cp, -50);
      expect(result.secondCp, 120);
      expect(result.bestUci, 'e7e5');
      expect(channel.sent, contains('setoption name MultiPV value 2'));
    });
  });
}
