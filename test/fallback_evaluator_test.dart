import 'package:chess_stats_pwa/services/fallback_evaluator.dart';
import 'package:chess_stats_pwa/services/move_classification_service.dart';
import 'package:chess_stats_pwa/services/position_evaluator.dart';
import 'package:flutter_test/flutter_test.dart';

class _Fixed implements PositionEvaluator {
  final Future<PositionEval?> Function() answer;
  int asked = 0;

  _Fixed(this.answer);

  @override
  Future<PositionEval?> evaluate(String fen) {
    asked++;
    return answer();
  }
}

void main() {
  const fen = 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1';

  test('Lichess connaît la position : pas de moteur local', () async {
    var engine = 0;
    final evaluator = FallbackEvaluator(_Fixed(() async => const PositionEval(18, 'e7e5')), (_) async {
      engine++;
      return const PositionAnalysis(0);
    });
    expect((await evaluator.evaluate(fen))!.cp, 18);
    expect(engine, 0);
    expect(evaluator.localCount, 0);
  });

  test('position inconnue, service saturé ou en erreur : moteur local', () async {
    for (final answer in <Future<PositionEval?> Function()>[
      () async => null,
      () async => throw const EvaluationRateLimited(),
      () async => throw const EvaluationUnavailable(503),
    ]) {
      final evaluator = FallbackEvaluator(_Fixed(answer), (_) async => const PositionAnalysis(-25, bestUci: 'c7c5'));
      final eval = await evaluator.evaluate(fen);
      expect(eval!.cp, -25);
      expect(eval.bestUci, 'c7c5');
      expect(evaluator.localCount, 1);
    }
  });

  test('moteur local gardé pour la session', () async {
    var engine = 0;
    final evaluator = FallbackEvaluator(_Fixed(() async => null), (_) async {
      engine++;
      return const PositionAnalysis(10, bestUci: 'e7e5');
    });
    await evaluator.evaluate(fen);
    await evaluator.evaluate(fen);
    expect(engine, 1);
  });

  test('moteur local indisponible : erreur de Lichess, ou position inconnue', () async {
    Future<PositionAnalysis?> broken(String _) async => throw UnsupportedError('pas de moteur');
    await expectLater(
      FallbackEvaluator(_Fixed(() async => throw const EvaluationRateLimited()), broken).evaluate(fen),
      throwsA(isA<EvaluationRateLimited>()),
    );
    expect(await FallbackEvaluator(_Fixed(() async => null), broken).evaluate(fen), isNull);
  });
}
