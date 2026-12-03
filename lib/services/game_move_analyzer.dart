import '../models/blunder.dart';
import '../models/move_quality.dart';
import 'blunder_service.dart';
import 'chess_engine.dart';
import 'game_phase_service.dart';
import 'move_classification_service.dart';
import 'player_profile_service.dart';
import 'position_evaluator.dart';

/// Analyse complète d'une partie : évalue chaque position (base
/// d'ouvertures Lichess tant qu'elle la connaît, puis moteur local) et
/// classe les coups du joueur, puis ses gaffes (BlunderService), et note la
/// précision des coups des deux camps (PlayerProfileService).
class GameMoveAnalyzer {
  /// Évaluation d'une position par le moteur local.
  final Future<PositionAnalysis?> Function(String fen) _engine;

  /// Base d'ouvertures (évaluations « cloud » de Lichess) ; null = aucune.
  final PositionEvaluator? _book;

  GameMoveAnalyzer(ChessEngine engine, {PositionEvaluator? book})
      : _engine = engine.analyse,
        _book = book;

  /// Pour les tests : [engine] évalue une position.
  GameMoveAnalyzer.withFunction(Future<PositionAnalysis?> Function(String fen) engine, {PositionEvaluator? book})
      : _engine = engine,
        _book = book;

  /// Qualité des coups et gaffes du joueur [white] dans [moveText] (PGN
  /// chess.com) ;
  /// null si les coups sont illisibles ou si [cancelled] devient vrai
  /// (vérifié avant chaque position). [onProgress] : de 0 à 1.
  Future<GameMoveAnalysis?> analyse(
    String moveText, {
    required bool white,
    int? baseTime,
    void Function(double)? onProgress,
    bool Function()? cancelled,
  }) async {
    final replay = MoveClassificationService.replay(moveText);
    if (replay == null) return null;
    final positions = <PositionAnalysis>[];
    final last = replay.fens.length - 1;
    var inBook = _book != null;
    for (var ply = 0; ply <= last; ply++) {
      if (cancelled?.call() ?? false) return null;
      final fen = replay.fens[ply];
      PositionAnalysis? position;
      final finalCp = replay.finalCp;
      if (ply == last && finalCp != null) {
        position = PositionAnalysis(finalCp, mate: finalCp != 0);
      } else {
        if (inBook && ply <= MoveClassificationService.maxBookPlies) {
          try {
            final eval = await _book!.evaluate(fen);
            if (eval != null) {
              position = PositionAnalysis(eval.cp, bestUci: eval.bestUci, book: ply > 0);
            } else {
              inBook = false;
            }
          } on Object {
            // Service saturé ou indisponible : moteur local pour la suite.
            inBook = false;
          }
        } else {
          inBook = false;
        }
        position ??= await _engine(fen) ?? const PositionAnalysis(0);
      }
      positions.add(position);
      onProgress?.call((ply + 1) / (last + 1));
    }
    final qualities = MoveClassificationService.classifyGame(replay, positions, white: white);
    final phases = GamePhaseService.analyze(moveText);
    // Gaffes classées dans la foulée, sans moteur : la réponse qui les punit
    // est le meilleur coup déjà calculé de la position obtenue.
    final blunders = qualities.contains(MoveQuality.blunder)
        ? BlunderService.find(replay, positions, qualities, white: white, phases: phases)
        : const <Blunder>[];
    return GameMoveAnalysis(
      MoveQualityCounts.of(qualities),
      blunders,
      PlayerProfileService.gameAccuracy(replay, positions, phases, white: white, baseTime: baseTime),
    );
  }
}
