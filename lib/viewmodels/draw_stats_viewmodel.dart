import 'package:flutter/foundation.dart';

import '../models/country_game.dart';
import '../services/chess_engine.dart';
import '../services/draw_outcome_service.dart';
import '../services/draw_stats_service.dart';
import 'filtered_stats_viewmodel.dart';

/// Carte « Parties nulles » : raisons, et bilan (défaites évitées, nulles
/// équilibrées, victoires manquées). Les nulles que leur raison ne suffit
/// pas à juger passent au moteur local, une position chacune, dès que la
/// carte est visible ([start]) ; toutes celles de la période, pour que
/// changer de filtre soit ensuite immédiat.
class DrawStatsViewModel extends FilteredStatsViewModel {
  final ChessEngine Function() _engineFactory;

  /// Nulles déjà passées au moteur ; null = impossible à juger.
  final Map<CountryGame, DrawOutcome?> _judged = Map.identity();
  bool _started = false;
  bool _disposed = false;

  DrawStatsViewModel(
    super.games, {
    ChessEngine Function()? engineFactory,
    super.timeClassFilter,
    super.colorFilter,
    super.openingFilter,
  }) : _engineFactory = engineFactory ?? ChessEngine.new;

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

  /// Carte visible : juge les nulles (une seule fois). Le moteur est arrêté
  /// à la fin. S'il ne marche pas, les nulles restantes sont « impossibles à
  /// juger ».
  Future<void> start() async {
    if (_started) return;
    _started = true;
    final toJudge = [
      for (final game in games)
        if (game.result == 'draw' && game.drawPosition != null) game
    ];
    if (toJudge.isEmpty) return;
    final engine = _engineFactory();
    var available = true;
    try {
      for (final game in toJudge) {
        DrawOutcome? outcome;
        if (available) {
          try {
            final analysis = await engine.analyse(game.drawPosition!);
            if (analysis != null) {
              outcome = DrawOutcomeService.fromEval(analysis.cp, white: game.playerColor == 'white');
            }
          } on Object catch (error) {
            debugPrint('Parties nulles : moteur indisponible ($error)');
            available = false;
          }
        }
        if (_disposed) return;
        _judged[game] = outcome;
        if (available) notifyListeners();
      }
      if (!available) notifyListeners();
    } finally {
      engine.dispose();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
