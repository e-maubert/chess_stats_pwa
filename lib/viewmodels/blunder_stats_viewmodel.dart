import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/blunder.dart';
import '../models/country_game.dart';
import '../services/blunder_stats_service.dart';
import '../services/chess_engine.dart';
import '../services/eval_store.dart';
import '../services/game_analysis_runner.dart';
import '../services/game_repository.dart';
import '../services/goal_service.dart';
import '../services/improvement_scope_service.dart';
import '../services/player_profile_service.dart';
import '../services/position_evaluator.dart';
import '../services/shared_eval_store.dart';

/// Cartes « Ton profil » et « Tes gaffes » (onglet « Axes d'amélioration ») :
/// une seule analyse pour les deux, sur les [gameCount]
/// dernières parties classées sur 3 mois de la cadence, la couleur et
/// l'ouverture choisies (cadence la plus jouée par défaut, comme
/// « Améliorer son ouverture »). Les parties déjà analysées (par la carte « Qualité des
/// coups » ou une visite précédente) sont relues ; les autres sont analysées
/// dès l'affichage de l'onglet ; celles gardées avant l'ajout de la précision
/// des coups (profil) sont analysées de nouveau.
class BlunderStatsViewModel extends ChangeNotifier {
  /// Nombre de parties analysées : assez pour avoir une dizaine de gaffes.
  static const int gameCount = 30;

  final GameAnalysisRunner _runner;
  final SharedEvalStore? _shared;

  /// Cadence analysée ; null sans partie classée sur la période.
  final String? timeClass;

  /// Parties visées, de la plus récente à la plus ancienne.
  final List<CountryGame> targets;

  /// Analyse par partie (absente = pas encore analysée, null = coups
  /// illisibles).
  final Map<CountryGame, GameMoveAnalysis?> _results = {};

  bool _running = false;
  bool _failed = false;
  bool _disposed = false;
  int _run = 0;

  /// Avancement de l'analyse en cours (0 à 1).
  final ValueNotifier<double> progress = ValueNotifier(0);

  BlunderStatsViewModel._(this._runner, this.timeClass, this.targets, this._shared, this.levelRating, this.goal, this._references);

  /// Charge les joueurs de la base comparés au joueur (même niveau, plus
  /// forts).
  final bool _references;

  /// Écart maximal (points) entre la médiane des classements du joueur et
  /// celle des joueurs de la base comparés : la forme fait varier le
  /// classement d'une centaine de points, une fenêtre plus étroite ne
  /// serait que du bruit.
  static const int levelWidth = 150;

  /// Joueurs de la base minimum pour tracer leur moyenne.
  static const int minLevelPlayers = 10;

  /// Niveau du joueur : médiane de ses classements dans la cadence
  /// [timeClass] sur la période analysée ; null sans classement connu.
  final int? levelRating;

  LevelProfile? _level;
  bool _levelRequested = false;

  /// Joueurs de la base du même niveau ([levelRating] ± [levelWidth]) ;
  /// null tant qu'inconnu, ou sans base.
  LevelProfile? get level => _level;

  /// Notes moyennes des joueurs du même niveau, s'ils sont au moins
  /// [minLevelPlayers] ; null sinon.
  ProfileScores? get levelScores {
    final level = _level;
    return level == null || level.players < minLevelPlayers ? null : level.scores;
  }

  Future<void> _loadLevel() async {
    final shared = _shared, rating = levelRating, timeClass = this.timeClass;
    if (shared == null || rating == null || timeClass == null || _levelRequested) return;
    _levelRequested = true;
    final level = await shared.levelProfile(
      timeClass: timeClass,
      rating: rating,
      width: levelWidth,
      days: ImprovementScopeService.period.days,
      perPlayer: gameCount,
      exclude: targets.firstOrNull?.playerId,
    );
    if (_disposed) return;
    if (level == null) {
      // Base injoignable : nouvel essai au prochain lancement de l'analyse.
      _levelRequested = false;
      return;
    }
    _level = level;
    _notify();
  }

  /// Objectif de classement dans la cadence [timeClass] (toutes couleurs et
  /// ouvertures) ; null avec trop peu de parties.
  final RatingGoal? goal;

  LevelProfile? _higher;
  bool _higherRequested = false;

  /// Joueurs de la base plus forts que le joueur
  /// ([GoalService.higherRating]), s'ils sont au moins [minLevelPlayers] ;
  /// null sinon, ou tant qu'inconnus.
  LevelProfile? get higher => (_higher?.players ?? 0) < minLevelPlayers ? null : _higher;

  Future<void> _loadHigher() async {
    final shared = _shared, goal = this.goal, timeClass = this.timeClass;
    if (shared == null || goal == null || timeClass == null || _higherRequested) return;
    _higherRequested = true;
    final higher = await shared.levelProfile(
      timeClass: timeClass,
      rating: GoalService.higherRating(goal.current),
      width: GoalService.higherWidth,
      days: ImprovementScopeService.period.days,
      perPlayer: gameCount,
      exclude: targets.firstOrNull?.playerId,
    );
    if (_disposed) return;
    if (higher == null) {
      _higherRequested = false;
      return;
    }
    _higher = higher;
    _notify();
  }

  factory BlunderStatsViewModel(
    List<CountryGame> games, {
    required DateTime now,
    required String username,
    required GameRepository repository,
    String? timeClassFilter,
    String? colorFilter,
    String? openingFilter,
    EvalStore? store,
    SharedEvalStore? shared,
    PositionEvaluator? book,
    ChessEngine Function()? engineFactory,
    bool references = true,
  }) {
    final (timeClass, targets) =
        select(games, now, timeClass: timeClassFilter, color: colorFilter, opening: openingFilter);
    final timeClassGames = [
      for (final game in ImprovementScopeService.periodGames(games, now))
        if (game.timeClass == timeClass) game
    ];
    return BlunderStatsViewModel._(
      GameAnalysisRunner(
        username: username,
        repository: repository,
        store: store,
        shared: shared,
        book: book,
        engineFactory: engineFactory,
      ),
      timeClass,
      targets,
      shared,
      PlayerProfileService.medianRating([for (final game in timeClassGames) game.rating]),
      GoalService.goal(timeClassGames),
      references,
    );
  }

  /// Cadence analysée (celle choisie, sinon la plus jouée en parties
  /// classées sur 3 mois) et ses [gameCount] parties les plus récentes de
  /// la couleur et de l'ouverture choisies (voir [ImprovementScopeService]).
  static (String?, List<CountryGame>) select(
    List<CountryGame> games,
    DateTime now, {
    String? timeClass,
    String? color,
    String? opening,
  }) {
    final scope = ImprovementScopeService.select(games, now, timeClass: timeClass, color: color, opening: opening);
    if (scope.timeClass == null) return (null, const []);
    final dated = [
      for (final game in scope.games)
        if (game.endTime != null) game
    ]..sort((a, b) => b.endTime!.compareTo(a.endTime!));
    return (scope.timeClass, dated.take(gameCount).toList());
  }

  bool get running => _running;
  bool get failed => _failed;

  /// Parties analysées (avec un résultat lisible).
  int get analysedGames => _results.values.where((analysis) => analysis != null).length;

  /// Toutes les parties visées ont un résultat.
  bool get complete => targets.every(_results.containsKey);

  /// Bilan des gaffes des parties déjà analysées.
  BlunderStats get stats => BlunderStatsService.summarize({
        for (final entry in _results.entries)
          if (entry.value != null) entry.key: entry.value!.blunders,
      });

  /// Profil du joueur et de ses adversaires sur les parties déjà analysées
  /// (avec la précision des coups).
  PlayerProfile get profile => PlayerProfileService.profile([
        for (final MapEntry(key: game, value: analysis) in _results.entries)
          if (analysis?.accuracy != null) (accuracy: analysis!.accuracy!, result: game.result),
      ]);

  /// Analyse gardée réutilisable : avec la précision des coups et les
  /// évaluations des positions (profil complet).
  static bool _usable(GameMoveAnalysis analysis) => analysis.accuracy?.complete ?? false;

  /// Relit les analyses gardées, puis analyse les parties restantes.
  Future<void> start() async {
    final run = ++_run;
    bool cancelled() => run != _run || _disposed;
    // Sans attendre l'analyse : le joueur est exclu des joueurs comparés,
    // ses parties n'y changent rien.
    if (_references) {
      unawaited(_loadLevel());
      unawaited(_loadHigher());
    }
    _failed = false;
    _running = true;
    progress.value = 0;
    _notify();
    try {
      for (final game in targets) {
        if (_results.containsKey(game)) continue;
        final stored = await _runner.stored(game);
        if (cancelled()) return;
        if (stored != null && _usable(stored)) _results[game] = stored;
      }
      _notify();
      await _runner.run(
        [
          for (final game in targets)
            if (!_results.containsKey(game)) game
        ],
        cancelled: cancelled,
        usable: _usable,
        onProgress: (value) => progress.value = value,
        onResult: (game, analysis) {
          _results[game] = analysis;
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
