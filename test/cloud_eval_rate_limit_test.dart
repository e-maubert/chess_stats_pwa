import 'package:chess_stats_pwa/services/position_evaluator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const a = 'rnbqkbnr/pppppppp/8/8/4P3/8/PPPP1PPP/RNBQKBNR b KQkq - 0 1';
  const b = 'rnbqkbnr/pppppppp/8/8/3P4/8/PPP1PPPP/RNBQKBNR b KQkq - 0 1';
  const ok = '{"pvs":[{"moves":"e7e5 g1f3","cp":18}]}';

  test('429 : pause d\'une minute sans aucune demande, puis reprise', () async {
    var now = DateTime.utc(2026, 12, 2, 12);
    var status = 429;
    var asked = 0;
    final service = CloudEvalService(
      client: MockClient((request) async {
        asked++;
        return http.Response(status == 200 ? ok : '', status);
      }),
      now: () => now,
    );

    await expectLater(
      service.evaluate(a),
      throwsA(isA<EvaluationRateLimited>()
          .having((e) => e.until, 'until', now.add(CloudEvalService.rateLimitPause))),
    );
    expect(asked, 1);
    expect(service.pausedUntil, now.add(CloudEvalService.rateLimitPause));

    // Pendant la pause : échec immédiat, sans demande (elle prolongerait le
    // blocage).
    status = 200;
    now = now.add(const Duration(seconds: 30));
    await expectLater(service.evaluate(b), throwsA(isA<EvaluationRateLimited>()));
    expect(asked, 1);

    // Pause finie : les demandes reprennent.
    now = now.add(const Duration(seconds: 31));
    expect(service.pausedUntil, isNull);
    expect((await service.evaluate(b))!.cp, 18);
    expect(asked, 2);
  });

  test('429 : demandes déjà en file abandonnées sans être envoyées', () async {
    var asked = 0;
    final service = CloudEvalService(client: MockClient((request) async {
      asked++;
      return http.Response('', 429);
    }));
    final results = await Future.wait([
      for (final fen in [a, b]) service.evaluate(fen).then<Object?>((e) => e, onError: (Object e) => e),
    ]);
    expect(results, everyElement(isA<EvaluationRateLimited>()));
    expect(asked, 1);
  });

  test('429 avec Retry-After lisible : pause de cette durée', () async {
    final now = DateTime.utc(2026, 12, 2, 12);
    final service = CloudEvalService(
      client: MockClient((request) async => http.Response('', 429, headers: {'retry-after': '29'})),
      now: () => now,
    );
    await expectLater(service.evaluate(a), throwsA(isA<EvaluationRateLimited>()));
    expect(service.pausedUntil, now.add(const Duration(seconds: 29)));
  });

  test('erreur du service : levée et pas gardée comme position inconnue', () async {
    var status = 503;
    final service = CloudEvalService(client: MockClient((request) async => http.Response(status == 200 ? ok : '', status)));
    await expectLater(service.evaluate(a), throwsA(isA<EvaluationUnavailable>()));
    status = 200;
    expect((await service.evaluate(a))!.cp, 18);
  });
}
