import 'package:flutter/foundation.dart';

import '../models/blunder.dart';
import '../models/country_game.dart';
import '../models/stats_period.dart';
import '../services/blunder_stats_service.dart';
import '../services/chess_engine.dart';
import '../services/eval_store.dart';
import '../services/game_analysis_runner.dart';
import '../services/game_repository.dart';
import '../services/opening_improvement_service.dart';
import '../services/position_evaluator.dart';
import '../services/stats_period_service.dart';

/// Carte « Tes gaffes » (onglet « Axes d'amélioration ») : les [gameCount]
/// dernières parties classées de la cadence la plus jouée sur 3 mois
/// (comme « Améliorer son ouverture » ; les filtres de la page ne
/// s'appliquent pas). Les parties déjà analysées (par la carte « Qualité des
/// coups » ou une visite précédente) sont relues ; les autres sont analysées
/// dès l'affichage de la carte.
class BlunderStatsViewModel extends ChangeNotifier {
  /// Nombre de parties analysées : assez pour avoir une dizaine de gaffes.
  static const int gameCount = 30;

  static const StatsPeriod period = StatsPeriod.threeMonths;

  final GameAnalysisRunner _runner;

  /// Cadence analysée ; null sans partie classée sur la période.
  final String? timeClass;

  /// Parties visées, de la plus récente à la plus ancienne.
  final List<CountryGame> targets;

  /// Gaffes par partie analysée (absente = pas encore analysée, null =
  /// coups illisibles).
  final Map<CountryGame, List<Blunder>?> _results = {};

  bool _running = false;
  bool _failed = false;
  bool _disposed = false;
  int _run = 0;

  /// Avancement de l'analyse en cours (0 à 1).
  final ValueNotifier<double> progress = ValueNotifier(0);

  BlunderStatsViewModel._(this._runner, this.timeClass, this.targets);

  factory BlunderStatsViewModel(
    List<CountryGame> games, {
    required DateTime now,
    required String username,
    required GameRepository repository,
    EvalStore? store,
    PositionEvaluator? book,
    ChessEngine Function()? engineFactory,
  }) {
    final (timeClass, targets) = select(games, now);
    return BlunderStatsViewModel._(
      GameAnalysisRunner(
        username: username,
        repository: repository,
        store: store,
        book: book,
        engineFactory: engineFactory,
      ),
      timeClass,
      targets,
    );
  }

  /// Cadence la plus jouée en parties classées sur [period], et ses
  /// [gameCount] parties les plus récentes.
  static (String?, List<CountryGame>) select(List<CountryGame> games, DateTime now) {
    final inPeriod = StatsPeriodService.filter(games, period, now, ratedOnly: true);
    final timeClass = OpeningImprovementService.mainTimeClass(inPeriod);
    if (timeClass == null) return (null, const []);
    final inClass = [
      for (final game in inPeriod)
        if (game.timeClass == timeClass && game.endTime != null) game
    ]..sort((a, b) => b.endTime!.compareTo(a.endTime!));
    return (timeClass, inClass.take(gameCount).toList());
  }

  bool get running => _running;
  bool get failed => _failed;

  /// Parties analysées (avec un résultat lisible).
  int get analysedGames => _results.values.where((blunders) => blunders != null).length;

  /// Toutes les parties visées ont un résultat.
  bool get complete => targets.every(_results.containsKey);

  /// Bilan des parties déjà analysées.
  BlunderStats get stats => BlunderStatsService.summarize({
        for (final entry in _results.entries)
          if (entry.value != null) entry.key: entry.value!,
      });

  /// Relit les analyses gardées, puis analyse les parties restantes.
  Future<void> start() async {
    final run = ++_run;
    bool cancelled() => run != _run || _disposed;
    _failed = false;
    _running = true;
    progress.value = 0;
    _notify();
    try {
      for (final game in targets) {
        if (_results.containsKey(game)) continue;
        final stored = await _runner.stored(game);
        if (cancelled()) return;
        if (stored != null) _results[game] = stored.blunders;
      }
      _notify();
      await _runner.run(
        [
          for (final game in targets)
            if (!_results.containsKey(game)) game
        ],
        cancelled: cancelled,
        onProgress: (value) => progress.value = value,
        onResult: (game, analysis) {
          _results[game] = analysis?.blunders;
          _notify();
        },
      );
    } catch (error) {
      debugPrint('Analyse des gaffes interrompue : $error');
      if (run == _run) _failed = true;
    } finally {
      if (run == _run) {
        _running = false;
        _notify();
      }
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _run++;
    _runner.dispose();
    progress.dispose();
    super.dispose();
  }
}
