import 'package:flutter/foundation.dart';

import '../models/country_game.dart';
import '../models/move_quality.dart';
import '../services/chess_engine.dart';
import '../services/eval_store.dart';
import '../services/game_move_analyzer.dart';
import '../services/game_repository.dart';
import '../services/game_storage_policy.dart';
import '../services/position_evaluator.dart';
import 'filtered_stats_viewmodel.dart';

/// Carte « Qualité des coups » : les dernières parties qui correspondent aux
/// filtres, analysées par le moteur local par tranches de [batchSize] (la
/// première lancée dès que la carte est visible, les suivantes à la
/// demande, [more]). Le résultat de chaque partie est gardé : seules les
/// nouvelles sont analysées, et revenir à un filtre déjà vu est immédiat.
class MoveQualityViewModel extends FilteredStatsViewModel {
  /// Nombre de parties d'une tranche.
  static const int batchSize = 15;

  final String username;
  final GameRepository _repository;
  final EvalStore? _store;
  final PositionEvaluator? _book;
  final ChessEngine Function() _engineFactory;
  ChessEngine? _engine;

  /// Résultat par partie ([EvalStore.moveQualityKey]) ; null = coups
  /// illisibles ou indisponibles.
  final Map<String, MoveQualityCounts?> _results = {};

  /// Coups déjà téléchargés (identité de la partie → PGN).
  final Map<String, String> _moves = {};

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
  final List<Duration> _gameTimes = [];

  /// Avancement de l'analyse en cours (0 à 1).
  final ValueNotifier<double> progress = ValueNotifier(0);

  MoveQualityViewModel(
    super.games, {
    required this.username,
    required GameRepository repository,
    EvalStore? store,
    PositionEvaluator? book,
    ChessEngine Function()? engineFactory,
    super.timeClassFilter,
    super.colorFilter,
    super.openingFilter,
  })  : _repository = repository,
        _store = store,
        _book = book,
        _engineFactory = engineFactory ?? ChessEngine.new {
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

  String _key(CountryGame game) =>
      EvalStore.moveQualityKey(GameStoragePolicy.identity(game), white: game.playerColor == 'white');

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
          if (_results[_key(game)] != null) _results[_key(game)]!,
      ]);

  /// Temps d'analyse des parties calculées pendant cette visite.
  List<Duration> get gameTimes => List.unmodifiable(_gameTimes);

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
    final store = _store;
    if (store == null) return;
    var found = false;
    for (final game in targets) {
      final key = _key(game);
      if (_results.containsKey(key)) continue;
      final counts = await store.getMoveQuality(key);
      if (counts != null && !_disposed) {
        _results[key] = counts;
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
      final missing = [
        for (final game in pending)
          if (!_moves.containsKey(GameStoragePolicy.identity(game))) game
      ];
      if (missing.isNotEmpty) _moves.addAll(await _repository.movesOf(username, missing));
      if (cancelled()) return;
      final analyzer = GameMoveAnalyzer(_engine ??= _engineFactory(), book: _book);
      for (final (index, game) in pending.indexed) {
        if (cancelled()) return;
        final key = _key(game);
        if (_results.containsKey(key)) continue;
        // Partie déjà gardée (analysée par une autre visite) ?
        final stored = await _store?.getMoveQuality(key);
        if (cancelled()) return;
        if (stored != null) {
          _results[key] = stored;
          _notify();
          continue;
        }
        final moves = _moves[GameStoragePolicy.identity(game)];
        _current = index + 1;
        _notify();
        if (moves == null) {
          _results[key] = null;
          continue;
        }
        final watch = Stopwatch()..start();
        final counts = await analyzer.analyse(
          moves,
          white: game.playerColor == 'white',
          cancelled: cancelled,
          onProgress: (value) {
            if (!cancelled()) progress.value = (index + value) / pending.length;
          },
        );
        if (cancelled()) return;
        _results[key] = counts;
        if (counts != null) {
          _gameTimes.add(watch.elapsed);
          await _store?.putMoveQuality(key, counts, end: game.endTime);
        }
        _notify();
      }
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
    _engine?.dispose();
    progress.dispose();
    super.dispose();
  }
}
