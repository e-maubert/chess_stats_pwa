import 'package:flutter/foundation.dart';

import '../models/blunder.dart';
import '../models/country_game.dart';
import '../services/chess_engine.dart';
import '../services/eval_store.dart';
import '../services/game_analysis_runner.dart';
import '../services/game_repository.dart';
import '../services/improvement_scope_service.dart';
import '../services/position_evaluator.dart';
import '../services/quality_trend_service.dart';
import '../services/shared_eval_store.dart';
import 'filtered_stats_viewmodel.dart';

/// Carte « Évolution de ta qualité de jeu » : précision du joueur et de ses
/// adversaires semaine par semaine sur la période, selon les filtres de la
/// page (dans la cadence choisie, ou la plus jouée : la précision d'une
/// cadence à l'autre ne se compare pas). Les analyses déjà gardées sont relues
/// quand la carte apparaît ([load]) ; le moteur n'analyse que ce qui manque
/// pour avoir [QualityTrendService.perWeek] parties par semaine, et
/// seulement à la demande ([start]), puis [batchSize] de plus ([more]).
class QualityTrendViewModel extends FilteredStatsViewModel {
  /// Parties ajoutées par [more].
  static const int batchSize = 15;

  final GameAnalysisRunner _runner;
  final DateTime now;

  /// Nombre de semaines de la période ([QualityTrendService.weekCount]).
  final int weekCount;

  /// Analyse par partie ([GameAnalysisRunner.key]) ; null = coups
  /// illisibles ou indisponibles.
  final Map<String, GameMoveAnalysis?> _results = {};

  /// Parties dont l'analyse était déjà gardée.
  final Set<String> _reused = {};

  int _extra = 0;
  List<CountryGame>? _cadenceGames;
  bool _visible = false;
  bool _loading = false;
  bool _running = false;
  bool _failed = false;
  bool _disposed = false;
  int _run = 0;
  int _current = 0;
  int _pendingCount = 0;

  /// Avancement de l'analyse en cours (0 à 1).
  final ValueNotifier<double> progress = ValueNotifier(0);

  /// [games] : parties de la période.
  QualityTrendViewModel(
    super.games, {
    required this.weekCount,
    required String username,
    required GameRepository repository,
    EvalStore? store,
    SharedEvalStore? shared,
    PositionEvaluator? book,
    ChessEngine Function()? engineFactory,
    DateTime? now,
    super.timeClassFilter,
    super.colorFilter,
    super.openingFilter,
  })  : now = now ?? repository.now,
        _runner = GameAnalysisRunner(
          username: username,
          repository: repository,
          store: store,
          shared: shared,
          book: book,
          engineFactory: engineFactory,
        );

  /// Cadence affichée : celle choisie, sinon la plus jouée ; null sans
  /// partie.
  String? get trendTimeClass => ImprovementScopeService.timeClass(filteredGames, timeClass);

  List<CountryGame> get _games => _cadenceGames ??= [
        for (final game in filteredGames)
          if (game.timeClass == trendTimeClass && QualityTrendService.weekOf(game, now, weekCount) != null) game
      ];

  String _key(CountryGame game) => GameAnalysisRunner.key(game);

  bool _analysed(CountryGame game) => _results[_key(game)] != null;

  /// Analyse gardée réutilisable : avec la précision des deux camps.
  static bool _usable(GameMoveAnalysis analysis) => analysis.accuracy != null && analysis.opponentCounts != null;

  /// Parties de la cadence sur la période.
  int get totalGames => _games.length;

  /// Parties analysées, dont [reusedGames] déjà analysées avant.
  int get analysedGames => _games.where(_analysed).length;
  int get reusedGames => _games.where((game) => _reused.contains(_key(game)) && _analysed(game)).length;

  /// Analyses gardées en cours de lecture.
  bool get loading => _loading;
  bool get running => _running;
  bool get failed => _failed;

  /// Parties qu'il reste à analyser pour avoir [QualityTrendService.perWeek]
  /// parties par semaine (plus celles demandées avec [more]).
  List<CountryGame> get pending => QualityTrendService.plan(
        QualityTrendService.byWeek(_games, now, weekCount),
        (game) => _results.containsKey(_key(game)),
        extra: _extra,
      );

  /// Parties de la cadence pas encore analysées.
  int get unanalysedGames => _games.where((game) => !_results.containsKey(_key(game))).length;

  /// Taille de la prochaine tranche ([more]) une fois [pending] analysé.
  int get nextBatch => unanalysedGames.clamp(0, batchSize);

  /// Numéro (à partir de 1) de la partie en cours, parmi [pendingCount].
  int get currentGame => _current;
  int get pendingCount => _pendingCount;

  /// Semaines de la carte, de la plus ancienne à la plus récente.
  List<TrendWeek> get weeks =>
      QualityTrendService.weeks(_games, (game) => _results[_key(game)], now, weekCount);

  /// Ce que montre l'évolution ; null si trop peu de semaines analysées.
  TrendVerdict? get verdict => QualityTrendService.verdict(weeks);

  /// Carte visible : relit les analyses gardées (sans calcul).
  void load() {
    _visible = true;
    _loadStored();
  }

  Future<void> _loadStored() async {
    final games = [
      for (final game in _games)
        if (!_results.containsKey(_key(game))) game
    ];
    if (games.isEmpty) return;
    _loading = true;
    _notify();
    for (final game in games) {
      final analysis = await _runner.stored(game);
      if (_disposed) return;
      if (analysis != null && _usable(analysis)) {
        _results[_key(game)] = analysis;
        _reused.add(_key(game));
      }
    }
    _loading = false;
    _notify();
  }

  /// Analyse les parties de [pending].
  void start() => _analyse();

  /// Ajoute [batchSize] parties et les analyse.
  void more() {
    _extra += batchSize;
    _analyse();
  }

  /// Interrompt l'analyse (la partie en cours n'est pas gardée).
  void stop() {
    _run++;
    _running = false;
    progress.value = 0;
    _notify();
  }

  /// Autres filtres : l'analyse en cours s'arrête, les parties demandées en
  /// plus aussi.
  @override
  void onFiltersChanged() {
    _cadenceGames = null;
    _extra = 0;
    if (_running) stop();
    if (_visible) _loadStored();
  }

  Future<void> _analyse() async {
    final run = ++_run;
    bool cancelled() => run != _run || _disposed;
    _failed = false;
    final pending = this.pending;
    _pendingCount = pending.length;
    _current = 0;
    progress.value = 0;
    if (pending.isEmpty) {
      _running = false;
      _notify();
      return;
    }
    _running = true;
    _notify();
    try {
      await _runner.run(
        pending,
        cancelled: cancelled,
        usable: _usable,
        onStart: (index) {
          _current = index + 1;
          _notify();
        },
        onProgress: (value) => progress.value = value,
        onResult: (game, analysis) {
          _results[_key(game)] = analysis;
          _notify();
        },
      );
    } catch (error) {
      debugPrint('Évolution de la qualité de jeu interrompue : $error');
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
    _runner.dispose();
    progress.dispose();
    super.dispose();
  }
}
