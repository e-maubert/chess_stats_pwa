import 'dart:math';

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

  final Random _random;

  GameMoveAnalyzer(ChessEngine engine, {PositionEvaluator? book, Random? random})
      : _engine = engine.analyse,
        _book = book,
        _random = random ?? Random();

  /// Pour les tests : [engine] évalue une position.
  GameMoveAnalyzer.withFunction(
    Future<PositionAnalysis?> Function(String fen) engine, {
    PositionEvaluator? book,
    Random? random,
  })  : _engine = engine,
        _book = book,
        _random = random ?? Random();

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
    final positions = await evaluate(replay, onProgress: onProgress, cancelled: cancelled);
    if (positions == null) return null;
    return classify(replay, moveText, positions, white: white, baseTime: baseTime);
  }

  /// Évaluation de chaque position de [replay] (une par entrée de
  /// [GameReplay.fens]) ; null si [cancelled] devient vrai.
  Future<List<PositionAnalysis>?> evaluate(
    GameReplay replay, {
    void Function(double)? onProgress,
    bool Function()? cancelled,
  }) async {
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
    return positions;
  }

  /// Qualité des coups, gaffes et précision du joueur [white] (et qualité
  /// des coups de son adversaire), à partir des
  /// évaluations [positions] des positions de [replay] (tiré de [moveText]).
  GameMoveAnalysis classify(
    GameReplay replay,
    String moveText,
    List<PositionAnalysis> positions, {
    required bool white,
    int? baseTime,
  }) {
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
      MoveQualityCounts.of(MoveClassificationService.classifyGame(replay, positions, white: !white)),
    );
  }

  /// Positions réanalysées pour vérifier une analyse relue.
  static const int verifiedPositions = 2;

  /// Écart d'évaluation toléré (centipions) quand le moteur local choisit un
  /// autre meilleur coup : le temps de calcul est fixe, la profondeur
  /// atteinte dépend de l'appareil.
  static const int tolerance = 150;

  /// L'analyse [positions] (relue dans la base partagée) correspond-elle à
  /// [replay] ? Même nombre de positions, même fin de partie, et
  /// [verifiedPositions] positions tirées au hasard parmi celles évaluées
  /// au moteur, réanalysées ici : même meilleur coup, ou évaluation à moins
  /// de [tolerance]. null si [cancelled] devient vrai.
  Future<bool?> verify(GameReplay replay, List<PositionAnalysis> positions, {bool Function()? cancelled}) async {
    final last = replay.fens.length - 1;
    if (positions.length != last + 1) return false;
    final finalCp = replay.finalCp;
    if (finalCp != null && positions[last].cp != finalCp) return false;
    final candidates = [
      for (var ply = 0; ply <= last; ply++)
        if (!positions[ply].book && positions[ply].bestUci != null && !(ply == last && finalCp != null)) ply
    ]..shuffle(_random);
    for (final ply in candidates.take(verifiedPositions)) {
      if (cancelled?.call() ?? false) return null;
      final fresh = await _engine(replay.fens[ply]);
      final stored = positions[ply];
      if (fresh == null) return false;
      if (fresh.bestUci != stored.bestUci && (fresh.cp - stored.cp).abs() > tolerance) return false;
    }
    return true;
  }
}
