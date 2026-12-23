import 'dart:async';

import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/services/chess_engine.dart';
import 'package:chess_stats_pwa/services/draw_outcome_service.dart';
import 'package:chess_stats_pwa/services/draw_stats_service.dart';
import 'package:chess_stats_pwa/services/eval_store.dart';
import 'package:chess_stats_pwa/viewmodels/draw_stats_viewmodel.dart';
import 'package:chess_stats_pwa/viewmodels/stats_filter_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

/// Moteur factice : les blancs ont une dame de plus dans toutes les
/// positions (score donné du point de vue du camp au trait, comme en UCI).
class _Channel implements UciChannel {
  static final List<String> positions = [];
  static int closed = 0;

  /// Avantage des blancs, en centipions.
  static int cp = 900;
  final _controller = StreamController<String>.broadcast();
  bool _whiteToMove = true;

  @override
  Stream<String> get lines => _controller.stream;

  @override
  void send(String command) {
    if (command.startsWith('position fen ')) {
      positions.add(command.substring('position fen '.length));
      _whiteToMove = command.split(' ')[3] == 'w';
    }
    final answer = switch (command) {
      'uci' => ['uciok'],
      'isready' => ['readyok'],
      final go when go.startsWith('go') => [
          'info depth 5 multipv 1 score cp ${_whiteToMove ? cp : -cp} pv a2a3',
          'bestmove a2a3',
        ],
      _ => const <String>[],
    };
    scheduleMicrotask(() => answer.forEach(_controller.add));
  }

  @override
  void close() => closed++;
}

const _whiteToMove = '4k3/8/8/8/8/8/8/Q3K3 w - - 0 1';
const _blackToMove = '4k3/8/8/8/8/8/8/Q3K3 b - - 0 1';

CountryGame _draw(DrawCause cause, {String color = 'white', String? position, String timeClass = 'blitz'}) =>
    CountryGame(
      opponent: 'bob',
      timeClass: timeClass,
      result: 'draw',
      playerColor: color,
      opening: 'Sicilian Defense',
      drawCause: cause,
      drawPosition: position,
      endTime: DateTime.utc(2026, 12, 10),
    );

void main() {
  setUp(() {
    _Channel.positions.clear();
    _Channel.closed = 0;
    _Channel.cp = 900;
  });

  test('raisons qui suffisent à juger la nulle, sans moteur', () {
    expect(DrawOutcomeService.fromCause(DrawCause.playerOutOfTime), DrawOutcome.winMissed);
    expect(DrawOutcomeService.fromCause(DrawCause.opponentOutOfTime), DrawOutcome.defeatAvoided);
    expect(DrawOutcomeService.fromCause(DrawCause.insufficientMaterial), DrawOutcome.balanced);
    expect(DrawOutcomeService.fromCause(DrawCause.repetition), isNull);
  });

  test('seuils : 75 % et 25 % de chances de gain, vus du joueur', () {
    expect(DrawOutcomeService.fromEval(300, white: true), DrawOutcome.winMissed);
    expect(DrawOutcomeService.fromEval(300, white: false), DrawOutcome.defeatAvoided);
    expect(DrawOutcomeService.fromEval(290, white: true), DrawOutcome.balanced);
    expect(DrawOutcomeService.fromEval(-300, white: true), DrawOutcome.defeatAvoided);
    expect(DrawOutcomeService.fromEval(-300, white: false), DrawOutcome.winMissed);
    expect(DrawOutcomeService.fromEval(0, white: true), DrawOutcome.balanced);
  });

  group('position à évaluer', () {
    test('position finale, compteur des 50 coups remis à zéro', () {
      expect(
        DrawOutcomeService.position(DrawCause.fiftyMoves, finalFen: '5RK1/8/r7/5k2/8/8/8/8 b - - 100 123'),
        '5RK1/8/r7/5k2/8/8/8/8 b - - 0 1',
      );
      expect(DrawOutcomeService.position(DrawCause.repetition), isNull);
    });

    test('aucune quand la raison suffit', () {
      expect(DrawOutcomeService.position(DrawCause.playerOutOfTime, finalFen: _whiteToMove), isNull);
    });

    test('pat : position avant le dernier coup', () {
      // Pat le plus court connu (Sam Loyd, 10 coups).
      const moves = '1. e3 a5 2. Qh5 Ra6 3. Qxa5 h5 4. h4 Rah6 5. Qxc7 f6 6. Qxd7+ Kf7 '
          '7. Qxb7 Qd3 8. Qxb8 Qh7 9. Qxc8 Kg6 10. Qe6 1/2-1/2';
      final numbered = moves.replaceAllMapped(
        RegExp(r'(\d+)\. (\S+) (?!1/2)(\S+)'),
        (match) => '${match[1]}. ${match[2]} ${match[1]}... ${match[3]}',
      );
      const stalemate = '5bnr/4p1pq/4Qpkr/7p/7P/4P3/PPPP1PP1/RNB1KBNR b KQ - 2 10';
      final position = DrawOutcomeService.position(DrawCause.stalemate, finalFen: stalemate, moveText: numbered);
      expect(position, startsWith('2Q2bnr/4p1pq/5pkr/7p/7P/4P3/PPPP1PP1/RNB1KBNR w'));
      // Coups illisibles ou incomplets : pas de jugement au hasard.
      expect(DrawOutcomeService.position(DrawCause.stalemate, finalFen: stalemate, moveText: '1. e3 1... a5'), isNull);
      expect(DrawOutcomeService.position(DrawCause.stalemate, finalFen: stalemate), isNull);
    });
  });

  test('bilan : une position par nulle, filtres sans nouveau calcul, moteur arrêté à la fin', () async {
    final timeClass = TimeClassViewModel();
    final viewModel = DrawStatsViewModel(
      [
        _draw(DrawCause.repetition, position: _whiteToMove),
        _draw(DrawCause.agreement, color: 'black', position: _blackToMove),
        _draw(DrawCause.stalemate, color: 'black', position: _whiteToMove, timeClass: 'bullet'),
        _draw(DrawCause.insufficientMaterial),
        _draw(DrawCause.other),
      ],
      engineFactory: () => ChessEngine(open: _Channel.new),
      timeClassFilter: timeClass,
    );
    expect((viewModel.balance.pending, viewModel.balance.unknown, viewModel.balance.judged), (3, 1, 1));

    await viewModel.start();
    await viewModel.start();
    expect(_Channel.positions, [_whiteToMove, _blackToMove, _whiteToMove]);
    expect(_Channel.closed, 1);
    var balance = viewModel.balance;
    expect((balance.pending, balance.unknown), (0, 1));
    expect(balance.counts, {DrawOutcome.winMissed: 1, DrawOutcome.defeatAvoided: 2, DrawOutcome.balanced: 1});
    expect(balance.rate(DrawOutcome.defeatAvoided), 0.5);

    timeClass.select('bullet');
    balance = viewModel.balance;
    expect(balance.counts, {DrawOutcome.defeatAvoided: 1});
    expect(_Channel.positions, hasLength(3));
    viewModel.dispose();
  });

  test('évaluation gardée : même bilan à la visite suivante, sans nouveau calcul', () async {
    final factory = newDatabaseFactoryMemory();
    Future<DrawBalance> visit({Duration moveTime = DrawStatsViewModel.moveTime}) async {
      final viewModel = DrawStatsViewModel(
        [_draw(DrawCause.repetition, position: _whiteToMove)],
        store: EvalStore(factory),
        engineFactory: () => ChessEngine(open: _Channel.new, moveTime: moveTime),
      );
      await viewModel.start();
      final balance = viewModel.balance;
      viewModel.dispose();
      return balance;
    }

    expect((await visit()).counts, {DrawOutcome.winMissed: 1});
    // Le moteur changerait d'avis : l'évaluation gardée l'emporte.
    _Channel.cp = 0;
    expect((await visit()).counts, {DrawOutcome.winMissed: 1});
    expect(_Channel.positions, hasLength(1));
    // Autres réglages du moteur : position évaluée de nouveau.
    expect((await visit(moveTime: const Duration(seconds: 1))).counts, {DrawOutcome.balanced: 1});

    // Partie qui n'est plus conservée : évaluation supprimée.
    final store = EvalStore(factory);
    final key = EvalStore.drawEvalKey(ChessEngine(moveTime: DrawStatsViewModel.moveTime).id, _whiteToMove);
    await store.purgeDrawEvals(DateTime.utc(2026, 12, 1));
    expect(await store.getDrawEval(key), 900);
    await store.purgeDrawEvals(DateTime.utc(2027, 1, 1));
    expect(await store.getDrawEval(key), isNull);
  });

  test('moteur indisponible : nulles « impossibles à juger », sans erreur', () async {
    final viewModel = DrawStatsViewModel(
      [_draw(DrawCause.repetition, position: _whiteToMove), _draw(DrawCause.playerOutOfTime)],
      engineFactory: () => ChessEngine(open: () => throw UnsupportedError('test')),
    );
    await viewModel.start();
    expect((viewModel.balance.pending, viewModel.balance.unknown, viewModel.balance.judged), (0, 1, 1));
    viewModel.dispose();
  });
}
