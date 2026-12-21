import 'dart:async';

import '../models/accuracy_profile.dart';
import '../models/blunder.dart';
import '../models/country_game.dart';
import '../models/move_quality.dart';
import 'chess_engine.dart';
import 'eval_store.dart';
import 'game_move_analyzer.dart';
import 'game_repository.dart';
import 'game_storage_policy.dart';
import 'move_classification_service.dart';
import 'player_profile_service.dart';
import 'position_evaluator.dart';
import 'shared_eval_store.dart';

/// Analyse au moteur des parties d'un joueur, commune aux cartes « Qualité
/// des coups » et « Tes gaffes » : une seule analyse par partie, qui donne
/// la qualité des coups et le détail des gaffes, gardée dans [EvalStore].
/// Une partie déjà analysée (par l'une ou l'autre carte, ou lors d'une
/// visite précédente) n'est jamais recalculée.
///
/// Une partie absente du stockage local est d'abord cherchée dans la base
/// partagée ([SharedEvalStore], analyses brutes des autres visiteurs),
/// vérifiée ([GameMoveAnalyzer.verify]), sinon analysée ici puis envoyée à
/// la base pour les visiteurs suivants. Les composantes du profil des deux
/// camps ([ScoreRow]) y sont envoyées avec, ou comparées à celles déjà
/// gardées (signalées si elles diffèrent).
class GameAnalysisRunner {
  final String username;
  final GameRepository _repository;
  final EvalStore? _store;
  final SharedEvalStore? _shared;
  final PositionEvaluator? _book;
  final ChessEngine Function() _engineFactory;
  ChessEngine? _engine;

  /// Coups déjà téléchargés (identité de la partie → PGN).
  final Map<String, String> _moves = {};

  GameAnalysisRunner({
    required this.username,
    required GameRepository repository,
    EvalStore? store,
    SharedEvalStore? shared,
    PositionEvaluator? book,
    ChessEngine Function()? engineFactory,
  })  : _repository = repository,
        _store = store,
        _shared = shared,
        _book = book,
        _engineFactory = engineFactory ?? ChessEngine.new;

  /// Clé de stockage de [game], vue par le joueur.
  static String key(CountryGame game) =>
      EvalStore.moveQualityKey(GameStoragePolicy.identity(game), white: game.playerColor == 'white');

  /// Lignes `game_scores` des deux camps de [game] (identifiant [gameId],
  /// analysée avec [engine]) d'après [accuracy] et les nombres de coups par
  /// qualité de chaque camp ([playerQualities], [opponentQualities], null si
  /// inconnus) ; seulement les camps dont on connaît l'identifiant
  /// chess.com, pour une cadence et une date connues.
  static List<ScoreRow> scoreRows(
    CountryGame game,
    String gameId,
    String engine,
    GameAccuracy accuracy, {
    MoveQualityCounts? playerQualities,
    MoveQualityCounts? opponentQualities,
  }) {
    final end = game.endTime;
    final evals = accuracy.evals;
    if (end == null || evals == null || !ScoreRow.timeClasses.contains(game.timeClass)) return const [];
    final white = game.playerColor == 'white';
    ScoreRow? row(bool player) {
      final id = player ? game.playerId : game.opponentId;
      if (id == null) return null;
      final sideWhite = player ? white : !white;
      return ScoreRow(
        gameId: gameId,
        engine: engine,
        color: sideWhite ? 'w' : 'b',
        playerId: id,
        rating: player ? game.rating : game.opponentRating,
        timeClass: game.timeClass,
        rated: game.rated,
        playedOn: end,
        stats: (
          accuracy: player ? accuracy.player : accuracy.opponent,
          moments: PlayerProfileService.moments(
            evals,
            white: sideWhite,
            result: player ? game.result : PlayerProfileService.opponentResult(game.result),
          ),
        ),
        qualities: player ? playerQualities : opponentQualities,
      );
    }

    return [row(true), row(false)].nonNulls.toList();
  }

  /// Analyse gardée de [game], null si aucune.
  Future<GameMoveAnalysis?> stored(CountryGame game) async => _store?.getMoveAnalysis(key(game));

  /// Analyse [games] dans l'ordre : [onResult] reçoit l'analyse de chaque
  /// partie (gardée, ou calculée puis gardée ; null = coups illisibles ou
  /// indisponibles). [onStart] est appelé (rang dans [games]) avant le
  /// calcul d'une partie, [onProgress] (0 à 1) pendant. S'arrête dès que
  /// [cancelled] devient vrai (la partie en cours n'est pas gardée) ; une
  /// erreur du moteur ou du téléchargement est propagée. [usable] : une
  /// analyse gardée qui ne le satisfait pas (plus ancienne, incomplète) est
  /// refaite.
  Future<void> run(
    List<CountryGame> games, {
    required bool Function() cancelled,
    bool Function(GameMoveAnalysis analysis)? usable,
    required void Function(CountryGame game, GameMoveAnalysis? analysis) onResult,
    void Function(int index)? onStart,
    void Function(double progress)? onProgress,
  }) async {
    if (games.isEmpty) return;
    // Analyses gardées en local (par une autre carte ou visite).
    final saved = <CountryGame, GameMoveAnalysis>{};
    for (final game in games) {
      final analysis = await stored(game);
      if (analysis != null && (usable?.call(analysis) ?? true)) saved[game] = analysis;
    }
    if (cancelled()) return;
    final toAnalyse = [
      for (final game in games)
        if (!saved.containsKey(game)) game
    ];
    final missing = [
      for (final game in toAnalyse)
        if (!_moves.containsKey(GameStoragePolicy.identity(game))) game
    ];
    if (missing.isNotEmpty) _moves.addAll(await _repository.movesOf(username, missing));
    if (cancelled()) return;
    final engine = _engine ??= _engineFactory();
    final shared = _shared;
    final sharedPositions = shared == null || toAnalyse.isEmpty
        ? const <String, List<PositionAnalysis>>{}
        : await shared.load(toAnalyse.map((game) => SharedEvalStore.gameId(game.url)).nonNulls, engine.id);
    if (cancelled()) return;
    // Composantes déjà gardées des parties relues, à vérifier.
    final sharedScores = sharedPositions.isEmpty
        ? const <(String, String), KeptScore>{}
        : await shared!.loadScores(sharedPositions.keys, engine.id);
    if (cancelled()) return;
    final analyzer = GameMoveAnalyzer(engine, book: _book);
    for (final (index, game) in games.indexed) {
      if (cancelled()) return;
      final kept = saved[game];
      if (kept != null) {
        onResult(game, kept);
        continue;
      }
      onStart?.call(index);
      final moves = _moves[GameStoragePolicy.identity(game)];
      final replay = moves == null ? null : MoveClassificationService.replay(moves);
      if (moves == null || replay == null) {
        onResult(game, null);
        continue;
      }
      final gameId = SharedEvalStore.gameId(game.url);
      var positions = gameId == null ? null : sharedPositions[gameId];
      if (positions != null) {
        final valid = await analyzer.verify(replay, positions, cancelled: cancelled);
        if (valid == null) return;
        if (!valid) {
          unawaited(shared!.report(gameId!, engine.id));
          positions = null;
        }
      }
      final fromShared = positions != null;
      positions ??= await analyzer.evaluate(
        replay,
        cancelled: cancelled,
        onProgress: (value) {
          if (!cancelled()) onProgress?.call((index + value) / games.length);
        },
      );
      if (cancelled() || positions == null) return;
      final white = game.playerColor == 'white';
      final analysis = analyzer.classify(replay, moves, positions, white: white, baseTime: game.baseTime);
      await _store?.putMoveAnalysis(key(game), analysis, end: game.endTime);
      final accuracy = analysis.accuracy;
      if (shared != null && gameId != null && accuracy != null) {
        final rows = scoreRows(
          game,
          gameId,
          engine.id,
          accuracy,
          playerQualities: analysis.counts,
          opponentQualities: analysis.opponentCounts,
        );
        if (fromShared) {
          final missing = <ScoreRow>[];
          for (final row in rows) {
            final kept = sharedScores[(gameId, row.color)];
            final qualities = row.qualities;
            final sameQualities = qualities == null ? null : SharedEvalStore.sameQualities(kept?.qualities, qualities);
            if (kept == null) {
              missing.add(row);
            } else if (kept.playerId != row.playerId ||
                !SharedEvalStore.sameStats(kept.stats, SharedEvalStore.encodeStats(row.stats)) ||
                sameQualities == false) {
              unawaited(shared.reportScore(gameId, engine.id, row.color));
            } else if (qualities != null && kept.qualities == null) {
              // Ligne d'avant les qualités : renvoyée pour les compléter.
              missing.add(row);
            }
          }
          unawaited(shared.saveScores(missing));
        } else {
          // Les composantes ne s'enregistrent que pour une partie déjà
          // dans game_evals : après ses positions.
          unawaited(shared.save(gameId, engine.id, positions).then((_) => shared.saveScores(rows)));
        }
      }
      onProgress?.call((index + 1) / games.length);
      onResult(game, analysis);
    }
  }

  void dispose() => _engine?.dispose();
}
