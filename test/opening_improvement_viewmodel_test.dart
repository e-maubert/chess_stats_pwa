import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/services/position_evaluator.dart';
import 'package:chess_stats_pwa/viewmodels/opening_improvement_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class _NoEval implements PositionEvaluator {
  @override
  Future<PositionEval?> evaluate(String fen) async => null;
}

class _RateLimited implements PositionEvaluator {
  @override
  Future<PositionEval?> evaluate(String fen) async => throw const EvaluationRateLimited();
}

/// Limite les [limited] premières demandes, puis évalue (coup du moteur =
/// coup joué : rien à corriger).
class _LimitedThenOk implements PositionEvaluator {
  int limited;
  int asked = 0;

  _LimitedThenOk(this.limited);

  @override
  Future<PositionEval?> evaluate(String fen) async {
    asked++;
    if (limited-- > 0) throw const EvaluationRateLimited();
    return null;
  }
}

class _Unavailable implements PositionEvaluator {
  @override
  Future<PositionEval?> evaluate(String fen) async => throw const EvaluationUnavailable(503);
}

void main() {
  final now = DateTime.utc(2026, 11, 26);

  CountryGame game(String timeClass, String color, {int daysAgo = 1, bool rated = true}) => CountryGame(
        opponent: 'x',
        timeClass: timeClass,
        result: 'loss',
        playerColor: color,
        opening: 'Scotch-Game',
        rated: rated,
        endTime: now.subtract(Duration(days: daysAgo)),
        openingMoves: const ['e4', 'e5', 'Nf3', 'Nc6'],
      );

  Future<void> settle(OpeningImprovementViewModel viewModel) async {
    while (viewModel.loading) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  test('cadence la plus jouée sur 3 mois, parties classées, chaque couleur', () async {
    final viewModel = OpeningImprovementViewModel(_NoEval());
    viewModel.analyze([
      for (var i = 0; i < 4; i++) game('blitz', 'white'),
      for (var i = 0; i < 3; i++) game('blitz', 'black', daysAgo: 80),
      for (var i = 0; i < 5; i++) game('rapid', 'white', rated: false),
      for (var i = 0; i < 5; i++) game('rapid', 'white', daysAgo: 100),
    ], now);
    await settle(viewModel);
    expect(viewModel.timeClass, 'blitz');
    expect(viewModel.white!.opening.games, hasLength(4));
    expect(viewModel.black!.opening.games, hasLength(3));
    expect(viewModel.white!.mistake, isNull);
    expect(viewModel.failed, isFalse);
  });

  test('filtres de la page : cadence, couleur et ouverture', () async {
    final games = [
      for (var i = 0; i < 6; i++) game('blitz', 'white'),
      for (var i = 0; i < 5; i++) game('rapid', 'black'),
    ];
    final viewModel = OpeningImprovementViewModel(_NoEval());
    viewModel.analyze(games, now, timeClass: 'rapid', color: 'black', opening: 'Scotch-Game');
    await settle(viewModel);
    expect(viewModel.timeClass, 'rapid');
    expect(viewModel.color, 'black');
    expect(viewModel.white, isNull);
    expect(viewModel.black!.opening.opening, 'Scotch-Game');
    expect(viewModel.black!.opening.games, hasLength(5));

    // Changement de filtre : nouvelle analyse (après une courte attente).
    viewModel.analyze(games, now, color: 'white');
    expect(viewModel.loading, isTrue);
    await settle(viewModel);
    expect(viewModel.timeClass, 'blitz');
    expect(viewModel.white!.opening.games, hasLength(6));
    expect(viewModel.black, isNull);
  });

  test('aucune partie classée : pas de cadence', () async {
    final viewModel = OpeningImprovementViewModel(_NoEval());
    viewModel.analyze([game('blitz', 'white', rated: false)], now);
    await settle(viewModel);
    expect(viewModel.timeClass, isNull);
  });

  test('service indisponible : échec signalé', () async {
    final viewModel = OpeningImprovementViewModel(_Unavailable());
    viewModel.analyze([for (var i = 0; i < 3; i++) game('blitz', 'white')], now);
    await settle(viewModel);
    expect(viewModel.failed, isTrue);
    expect(viewModel.rateLimited, isFalse);
  });

  test('service saturé : pause puis reprise automatique', () async {
    final waits = <Duration>[];
    DateTime? pausedDuringWait;
    late OpeningImprovementViewModel viewModel;
    final evaluator = _LimitedThenOk(2);
    viewModel = OpeningImprovementViewModel(
      evaluator,
      clock: () => now,
      wait: (delay) async {
        waits.add(delay);
        pausedDuringWait = viewModel.pausedUntil;
      },
    );
    viewModel.analyze([for (var i = 0; i < 3; i++) game('blitz', 'white')], now);
    await settle(viewModel);
    expect(waits, [OpeningImprovementViewModel.defaultPause, OpeningImprovementViewModel.defaultPause]);
    expect(pausedDuringWait, now.add(OpeningImprovementViewModel.defaultPause));
    expect(viewModel.pausedUntil, isNull);
    expect(viewModel.failed, isFalse);
    expect(viewModel.white, isNotNull);
  });

  test('service saturé trop longtemps : échec « limite de demandes »', () async {
    var waits = 0;
    final viewModel = OpeningImprovementViewModel(_RateLimited(), wait: (_) async => waits++);
    viewModel.analyze([for (var i = 0; i < 3; i++) game('blitz', 'white')], now);
    await settle(viewModel);
    expect(waits, OpeningImprovementViewModel.maxPauses);
    expect(viewModel.failed, isTrue);
    expect(viewModel.rateLimited, isTrue);
  });
}
