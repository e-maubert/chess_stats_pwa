import '../models/blunder.dart';
import '../models/country_game.dart';
import 'chess_engine.dart';
import 'eval_store.dart';
import 'game_move_analyzer.dart';
import 'game_repository.dart';
import 'game_storage_policy.dart';
import 'position_evaluator.dart';

/// Analyse au moteur des parties d'un joueur, commune aux cartes « Qualité
/// des coups » et « Tes gaffes » : une seule analyse par partie, qui donne
/// la qualité des coups et le détail des gaffes, gardée dans [EvalStore].
/// Une partie déjà analysée (par l'une ou l'autre carte, ou lors d'une
/// visite précédente) n'est jamais recalculée.
class GameAnalysisRunner {
  final String username;
  final GameRepository _repository;
  final EvalStore? _store;
  final PositionEvaluator? _book;
  final ChessEngine Function() _engineFactory;
  ChessEngine? _engine;

  /// Coups déjà téléchargés (identité de la partie → PGN).
  final Map<String, String> _moves = {};

  GameAnalysisRunner({
    required this.username,
    required GameRepository repository,
    EvalStore? store,
    PositionEvaluator? book,
    ChessEngine Function()? engineFactory,
  })  : _repository = repository,
        _store = store,
        _book = book,
        _engineFactory = engineFactory ?? ChessEngine.new;

  /// Clé de stockage de [game], vue par le joueur.
  static String key(CountryGame game) =>
      EvalStore.moveQualityKey(GameStoragePolicy.identity(game), white: game.playerColor == 'white');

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
    final missing = [
      for (final game in games)
        if (!_moves.containsKey(GameStoragePolicy.identity(game))) game
    ];
    if (missing.isNotEmpty) _moves.addAll(await _repository.movesOf(username, missing));
    if (cancelled()) return;
    final analyzer = GameMoveAnalyzer(_engine ??= _engineFactory(), book: _book);
    for (final (index, game) in games.indexed) {
      if (cancelled()) return;
      // Partie déjà gardée (analysée par une autre carte ou visite) ?
      final saved = await stored(game);
      if (cancelled()) return;
      if (saved != null && (usable?.call(saved) ?? true)) {
        onResult(game, saved);
        continue;
      }
      onStart?.call(index);
      final moves = _moves[GameStoragePolicy.identity(game)];
      if (moves == null) {
        onResult(game, null);
        continue;
      }
      final analysis = await analyzer.analyse(
        moves,
        white: game.playerColor == 'white',
        baseTime: game.baseTime,
        cancelled: cancelled,
        onProgress: (value) {
          if (!cancelled()) onProgress?.call((index + value) / games.length);
        },
      );
      if (cancelled()) return;
      if (analysis != null) await _store?.putMoveAnalysis(key(game), analysis, end: game.endTime);
      onResult(game, analysis);
    }
  }

  void dispose() => _engine?.dispose();
}
