import 'package:flutter/foundation.dart';

import '../models/blunder.dart';
import '../models/country_game.dart';
import '../models/move_quality.dart';
import '../services/chess_engine.dart';
import '../services/eval_store.dart';
import '../services/game_analysis_runner.dart';
import '../services/game_repository.dart';
import '../services/position_evaluator.dart';
import '../services/shared_eval_store.dart';
import '../services/improvement_scope_service.dart';
import 'blunder_stats_viewmodel.dart';
import 'filtered_stats_viewmodel.dart';

/// Carte « Qualité des coups » : les dernières parties qui correspondent aux
/// filtres, analysées par le moteur local par tranches de [batchSize] (la
/// première lancée dès que la carte est visible, les suivantes à la
/// demande, [more]). Le résultat de chaque partie est gardé : seules les
/// nouvelles sont analysées, et revenir à un filtre déjà vu est immédiat.
/// L'analyse (GameAnalysisRunner) classe aussi les gaffes, pour la carte
/// « Tes gaffes ».
class MoveQualityViewModel extends FilteredStatsViewModel {
  /// Nombre de parties d'une tranche.
  static const int batchSize = 15;

  final String username;
  final GameAnalysisRunner _runner;
  final SharedEvalStore? _shared;

  /// Niveau du joueur par cadence : médiane de ses classements sur 3 mois
  /// (parties classées), comme pour le profil ; base de la comparaison avec
  /// les joueurs du même niveau.
  final Map<String, int?> levelRatings;

  /// Qualité des coups des joueurs du même niveau, par cadence et niveau
  /// (null = base injoignable) ; en cours de chargement dans [_levelLoading].
  final Map<String, LevelMoveQuality?> _levels = {};
  final Set<String> _levelLoading = {};

  /// Résultat par partie ([EvalStore.moveQualityKey]) ; null = coups
  /// illisibles ou indisponibles.
  final Map<String, GameMoveAnalysis?> _results = {};

  int _limit = batchSize;
  List<CountryGame>? _matching;
  bool _active = false;
  bool _started = false;
  bool _running = false;
  bool _failed = false;
  bool _disposed = false;
  int _run = 0;
  int _current = 0;
  int _pendingCount = 0;

  /// Avancement de l'analyse en cours (0 à 1).
  final ValueNotifier<double> progress = ValueNotifier(0);

  MoveQualityViewModel(
    super.games, {
    required this.username,
    required GameRepository repository,
    EvalStore? store,
    SharedEvalStore? shared,
    PositionEvaluator? book,
    ChessEngine Function()? engineFactory,
    this.levelRatings = const {},
    super.timeClassFilter,
    super.colorFilter,
    super.openingFilter,
  })  : _shared = shared,
        _runner = GameAnalysisRunner(
          username: username,
          repository: repository,
          store: store,
          shared: shared,
          book: book,
          engineFactory: engineFactory,
        ) {
    _loadStored();
  }

  /// Parties qui correspondent aux filtres, de la plus récente à la plus
  /// ancienne.
  List<CountryGame> get _matchingGames => _matching ??= _selectMatching();

  List<CountryGame> _selectMatching() {
    final timeClass = this.timeClass;
    return [
      for (final game in filteredGames)
        if ((timeClass == null || game.timeClass == timeClass) && game.endTime != null) game
    ]..sort((a, b) => b.endTime!.compareTo(a.endTime!));
  }

  /// Parties visées : les [_limit] plus récentes.
  List<CountryGame> get targets => _matchingGames.take(_limit).toList();

  /// Parties de la période et des filtres pas encore visées.
  int get remainingGames => (_matchingGames.length - _limit).clamp(0, _matchingGames.length);

  /// Taille de la prochaine tranche ([more]).
  int get nextBatch => remainingGames.clamp(0, batchSize);

  String _key(CountryGame game) => GameAnalysisRunner.key(game);

  /// Analyse lancée (et pas interrompue) : elle reprend à chaque filtre.
  bool get active => _active;

  /// Analyse interrompue par l'utilisateur ([stop]) : elle ne reprend que
  /// sur demande.
  bool get stopped => _started && !_active;
  bool get running => _running;
  bool get failed => _failed;

  /// Toutes les parties visées ont un résultat.
  bool get complete => targets.every((game) => _results.containsKey(_key(game)));

  /// Parties analysées (avec un résultat lisible).
  int get analysedGames => targets.where((game) => _results[_key(game)] != null).length;

  /// Numéro (à partir de 1) de la partie en cours d'analyse, parmi
  /// [pendingCount].
  int get currentGame => _current;
  int get pendingCount => _pendingCount;

  /// Qualité des coups, toutes parties visées confondues.
  MoveQualityCounts get counts => MoveQualityCounts.sum([
        for (final game in targets)
          if (_results[_key(game)] case final analysis?) analysis.counts,
      ]);

  /// Qualité des coups des adversaires dans les mêmes parties, toutes
  /// confondues (leur moyenne, coup par coup).
  MoveQualityCounts get opponentCounts => MoveQualityCounts.sum([
        for (final game in targets)
          if (_results[_key(game)]?.opponentCounts case final counts?) counts,
      ]);

  /// Analyse gardée réutilisable : avec la qualité des coups de
  /// l'adversaire (sinon refaite, rapide si la base partagée a la partie).
  static bool _usable(GameMoveAnalysis analysis) => analysis.opponentCounts != null;

  /// Gaffes par partie analysée, en moyenne ; null tant qu'aucune partie
  /// n'est analysée.
  double? get blundersPerGame {
    final games = analysedGames;
    return games == 0 ? null : counts[MoveQuality.blunder] / games;
  }

  /// Cadence de la comparaison avec les joueurs du même niveau : celle
  /// choisie, sinon celle de toutes les parties visées si elles en ont une
  /// seule ; null sinon (cadences mêlées, rien à comparer).
  String? get levelTimeClass {
    final chosen = timeClass;
    if (chosen != null) return chosen;
    final classes = {for (final game in targets) game.timeClass};
    return classes.length == 1 ? classes.single : null;
  }

  /// Niveau du joueur dans [levelTimeClass] ; null si inconnu.
  int? get levelRating => levelRatings[levelTimeClass];

  String? get _levelKey {
    final timeClass = levelTimeClass, rating = levelRating;
    return timeClass == null || rating == null ? null : '$timeClass|$rating';
  }

  /// Joueurs du même niveau ([BlunderStatsViewModel.levelWidth] points
  /// autour de [levelRating], dans [levelTimeClass]) : null tant qu'inconnus
  /// ou sans base. Demandés avec [loadLevel].
  LevelMoveQuality? get level => _levels[_levelKey];

  /// Joueurs du même niveau en cours de chargement.
  bool get levelLoading => _levelLoading.contains(_levelKey);

  /// Demande la qualité des coups des joueurs du même niveau (une fois par
  /// cadence et niveau ; de nouveau après un échec).
  Future<void> loadLevel() async {
    final shared = _shared, key = _levelKey, timeClass = levelTimeClass, rating = levelRating;
    if (shared == null || key == null || timeClass == null || rating == null) return;
    if (_levels[key] != null || _levelLoading.contains(key)) return;
    _levelLoading.add(key);
    final level = await shared.levelMoveQuality(
      timeClass: timeClass,
      rating: rating,
      width: BlunderStatsViewModel.levelWidth,
      days: ImprovementScopeService.period.days,
      perPlayer: BlunderStatsViewModel.gameCount,
      exclude: targets.firstOrNull?.playerId,
    );
    _levelLoading.remove(key);
    if (_disposed) return;
    _levels[key] = level;
    _notify();
  }

  /// Carte visible : lance l'analyse la première fois seulement (pas après
  /// une interruption).
  void startIfNew() {
    if (_started) return;
    start();
  }

  /// Lance (ou reprend) l'analyse des parties visées.
  void start() {
    _started = true;
    _active = true;
    _analyse();
  }

  /// Ajoute une tranche de parties plus anciennes et l'analyse.
  void more() {
    _limit += batchSize;
    _loadStored();
    start();
  }

  /// Interrompt l'analyse (la partie en cours n'est pas gardée).
  void stop() {
    _active = false;
    _run++;
    _running = false;
    progress.value = 0;
    _notify();
  }

  @override
  void onFiltersChanged() {
    _matching = null;
    _limit = batchSize;
    _loadStored();
    if (_active) _analyse();
  }

  /// Résultats gardés des parties visées (sans calcul).
  Future<void> _loadStored() async {
    var found = false;
    for (final game in targets) {
      final key = _key(game);
      if (_results.containsKey(key)) continue;
      final analysis = await _runner.stored(game);
      if (analysis != null && _usable(analysis) && !_disposed) {
        _results[key] = analysis;
        found = true;
      }
    }
    if (found) _notify();
  }

  Future<void> _analyse() async {
    final run = ++_run;
    bool cancelled() => run != _run || _disposed;
    _failed = false;
    final pending = [
      for (final game in targets)
        if (!_results.containsKey(_key(game))) game
    ];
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
      debugPrint('Analyse des coups interrompue : $error');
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
