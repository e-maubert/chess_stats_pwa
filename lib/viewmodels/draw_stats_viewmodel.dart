import 'package:flutter/foundation.dart';

import '../models/country_game.dart';
import '../services/chess_engine.dart';
import '../services/draw_outcome_service.dart';
import '../services/draw_stats_service.dart';
import '../services/eval_store.dart';
import 'filtered_stats_viewmodel.dart';

/// Carte « Parties nulles » : raisons, et bilan (défaites évitées, nulles
/// équilibrées, victoires manquées). Les nulles que leur raison ne suffit
/// pas à juger passent au moteur local, une position chacune, dès que la
/// carte est visible ([start]) ; toutes celles de la période, pour que
/// changer de filtre soit ensuite immédiat. Les évaluations sont gardées
/// ([EvalStore]) : le bilan ne change pas d'une visite à l'autre.
class DrawStatsViewModel extends FilteredStatsViewModel {
  /// Temps de calcul par position, plus long que pour l'analyse des coups :
  /// une seule position par partie, et le résultat dépend moins de la charge
  /// de l'appareil.
  static const Duration moveTime = Duration(milliseconds: 300);

  final EvalStore? _store;
  final ChessEngine Function() _engineFactory;

  /// Nulles déjà passées au moteur ; null = impossible à juger.
  final Map<CountryGame, DrawOutcome?> _judged = Map.identity();
  bool _started = false;
  bool _disposed = false;

  DrawStatsViewModel(
    super.games, {
    EvalStore? store,
    ChessEngine Function()? engineFactory,
    super.timeClassFilter,
    super.colorFilter,
    super.openingFilter,
  })  : _store = store,
        _engineFactory = engineFactory ?? (() => ChessEngine(moveTime: moveTime));

  DrawStats get stats => DrawStatsService.aggregate(filteredGames, timeClass: timeClass);

  /// Bilan des nulles qui correspondent aux filtres.
  DrawBalance get balance {
    final timeClass = this.timeClass;
    final counts = <DrawOutcome, int>{};
    var pending = 0, unknown = 0;
    for (final game in filteredGames) {
      if (game.result != 'draw' || (timeClass != null && game.timeClass != timeClass)) continue;
      final outcome = DrawOutcomeService.fromCause(game.drawCause) ?? _judged[game];
      if (outcome != null) {
        counts[outcome] = (counts[outcome] ?? 0) + 1;
      } else if (game.drawPosition == null || _judged.containsKey(game)) {
        unknown++;
      } else {
        pending++;
      }
    }
    return DrawBalance(counts: counts, pending: pending, unknown: unknown);
  }

  /// Carte visible : juge les nulles (une seule fois), d'abord avec les
  /// évaluations gardées, puis avec le moteur pour les autres. Le moteur est
  /// arrêté à la fin. S'il ne marche pas, les nulles restantes sont
  /// « impossibles à juger ».
  Future<void> start() async {
    if (_started) return;
    _started = true;
    final toJudge = [
      for (final game in games)
        if (game.result == 'draw' && game.drawPosition != null) game
    ];
    if (toJudge.isEmpty) return;
    // Moteur créé tout de suite pour ses réglages (clé de stockage) ; il ne
    // se charge qu'à la première position évaluée.
    final engine = _engineFactory();
    try {
      final missing = await _judgeStored(toJudge, engine.id);
      if (_disposed) return;
      if (missing.length < toJudge.length) notifyListeners();
      for (final (index, game) in missing.indexed) {
        final int? cp;
        try {
          cp = (await engine.analyse(game.drawPosition!))?.cp;
        } on Object catch (error) {
          debugPrint('Parties nulles : moteur indisponible ($error)');
          if (_disposed) return;
          for (final game in missing.skip(index)) {
            _judged[game] = null;
          }
          notifyListeners();
          return;
        }
        if (cp != null) {
          await _store?.putDrawEval(EvalStore.drawEvalKey(engine.id, game.drawPosition!), cp, end: game.endTime);
        }
        if (_disposed) return;
        _judged[game] = cp == null ? null : _outcome(game, cp);
        notifyListeners();
      }
    } finally {
      engine.dispose();
    }
  }

  /// Juge les nulles [draws] déjà évaluées par le moteur [engine] ; renvoie
  /// les autres.
  Future<List<CountryGame>> _judgeStored(List<CountryGame> draws, String engine) async {
    final store = _store;
    if (store == null) return draws;
    final evals = await Future.wait([
      for (final game in draws) store.getDrawEval(EvalStore.drawEvalKey(engine, game.drawPosition!)),
    ]);
    final missing = <CountryGame>[];
    for (final (index, game) in draws.indexed) {
      final cp = evals[index];
      if (cp == null) {
        missing.add(game);
      } else {
        _judged[game] = _outcome(game, cp);
      }
    }
    return missing;
  }

  static DrawOutcome _outcome(CountryGame game, int cp) =>
      DrawOutcomeService.fromEval(cp, white: game.playerColor == 'white');

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
