import 'move_classification_service.dart';
import 'position_evaluator.dart';

/// Évaluations de [_primary] (base cloud de Lichess), et du moteur local en
/// secours : position inconnue de Lichess, service saturé (429) ou en
/// erreur.
///
/// Les évaluations du moteur local, moins profondes, ne sont gardées que
/// pour la session : pas dans le stockage local des évaluations Lichess, qui
/// sert aussi de base d'ouvertures à la qualité des coups.
class FallbackEvaluator implements PositionEvaluator {
  final PositionEvaluator _primary;
  final Future<PositionAnalysis?> Function(String fen) _engine;
  final Map<String, PositionEval?> _local = {};

  FallbackEvaluator(this._primary, this._engine);

  /// Positions évaluées par le moteur local.
  int get localCount => _local.values.where((eval) => eval != null).length;

  @override
  Future<PositionEval?> evaluate(String fen) async {
    Exception? primaryError;
    StackTrace? primaryStack;
    try {
      final eval = await _primary.evaluate(fen);
      if (eval != null) return eval;
    } on Exception catch (e, stack) {
      primaryError = e;
      primaryStack = stack;
    }
    try {
      if (_local.containsKey(fen)) return _local[fen];
      final analysis = await _engine(fen);
      return _local[fen] = analysis == null ? null : PositionEval(analysis.cp, analysis.bestUci);
    } on Object {
      // Moteur local indisponible : l'erreur de Lichess, s'il y en a eu une
      // (la carte attend alors la fin de la pause).
      if (primaryError != null) Error.throwWithStackTrace(primaryError, primaryStack!);
      return null;
    }
  }
}
