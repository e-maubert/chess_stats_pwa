import 'dart:math' as math;

import 'package:chess/chess.dart';

import '../models/move_quality.dart';
import 'game_phase_service.dart';
import 'opening_improvement_service.dart';
import 'position_evaluator.dart';

/// Évaluation d'une position pour le classement des coups.
class PositionAnalysis {
  /// Avantage en centipions du point de vue des blancs (mat = ±
  /// [PositionEval.mateCp]).
  final int cp;

  /// Meilleur coup (UCI), null si inconnu.
  final String? bestUci;

  /// Évaluation (blancs) du 2e meilleur coup ; null si inconnue ou s'il n'y
  /// a qu'un coup légal.
  final int? secondCp;

  /// Position connue de la base d'ouvertures (coup « théorique »).
  final bool book;

  /// Mat forcé (ou partie terminée par un mat) : [cp] vaut alors ±
  /// [PositionEval.mateCp]. Un gros avantage matériel peut aussi valoir
  /// ±[PositionEval.mateCp] (score plafonné) sans être un mat.
  final bool mate;

  const PositionAnalysis(this.cp, {this.bestUci, this.secondCp, this.book = false, this.mate = false});
}

/// Un demi-coup rejoué : position de départ, coup joué et ce qu'il faut
/// savoir pour le classer sans moteur.
class ReplayedMove {
  /// Position avant le coup (FEN).
  final String fenBefore;

  /// Coup joué en UCI (ex. `e2e4`, roque `e1g1`, promotion `e7e8q`).
  final String uci;

  /// Nombre de coups légaux dans la position de départ.
  final int legalMoves;

  /// Le coup laisse en prise une pièce (au moins un fou ou un cavalier) :
  /// l'adversaire peut la prendre et gagner du matériel.
  final bool sacrifice;

  const ReplayedMove({required this.fenBefore, required this.uci, required this.legalMoves, required this.sacrifice});
}

/// Partie rejouée : positions successives (une de plus que de coups).
class GameReplay {
  final List<String> fens;
  final List<ReplayedMove> moves;

  /// Évaluation de la dernière position si la partie s'y termine (mat ou
  /// pat / matériel insuffisant), null sinon (elle s'évalue au moteur).
  final int? finalCp;

  const GameReplay(this.fens, this.moves, this.finalCp);
}

/// Classement de chaque coup du joueur, à partir des évaluations des
/// positions de la partie, selon la perte de « chances de gain » (même
/// formule que Lichess : de 0 à 100 %).
///
/// Règles (pourcentages = chances de gain du joueur) :
/// - Théorie : position obtenue connue de la base d'ouvertures (Lichess),
///   sans perte d'au moins [decentLoss].
/// - Meilleur coup (ou perte < [perfectLoss]) :
///   - Génial : il sacrifie une pièce et la position reste au moins
///     équilibrée, sans être déjà gagnée d'avance ;
///   - Seul coup : le 2e meilleur coup perdait au moins [onlyMoveGap] ;
///   - Remarquable : seul coup qui punit une erreur de l'adversaire ;
///   - Parfait : sinon.
/// - Occasion manquée : l'adversaire venait de faire une erreur (perte ≥
///   [opponentErrorLoss]) et le coup rend une bonne partie de l'avantage,
///   sans faire pire qu'avant l'erreur.
/// - Sinon, selon la perte : Très bon, Correct, Imprécis, Erreur, Gaffe.
/// Un coup forcé (un seul coup légal) n'est pas classé.
class MoveClassificationService {
  /// Version des règles de classement : les nombres de coups par qualité
  /// partagés (game_scores.qualities) n'en mélangent pas deux. À
  /// incrémenter si un seuil ou une règle change.
  static const int version = 1;

  static const double perfectLoss = 1;
  static const double veryGoodLoss = 2;
  static const double decentLoss = 5;
  static const double impreciseLoss = 10;
  static const double mistakeLoss = 20;
  static const double onlyMoveGap = 20;
  static const double opponentErrorLoss = 10;
  static const double missLoss = 5;

  /// Au-delà, la position est déjà gagnée : pas de « Génial ».
  static const double geniusMaxWin = 90;

  /// Nombre maximal de demi-coups « théoriques » (au-delà, la base n'est
  /// plus interrogée).
  static const int maxBookPlies = 30;

  /// Chances de gain (0 à 100) pour un avantage [cp] du point de vue du
  /// joueur.
  static double winPercent(int cp) => 50 + 50 * (2 / (1 + math.exp(-0.00368208 * cp)) - 1);

  /// Qualité du coup joué depuis [before] (position obtenue : [after]) par
  /// le camp [white]. [beforeOpponent] : position avant le coup précédent
  /// de l'adversaire (null au premier coup).
  static MoveQuality? classify({
    required PositionAnalysis before,
    required PositionAnalysis after,
    PositionAnalysis? beforeOpponent,
    required bool white,
    required ReplayedMove move,
  }) {
    if (move.legalMoves <= 1) return null;
    final sign = white ? 1 : -1;
    final winBefore = winPercent(sign * before.cp);
    final winAfter = winPercent(sign * after.cp);
    final loss = math.max(0.0, winBefore - winAfter);
    // Position connue, mais une vraie faute reste une faute.
    if (after.book && loss < decentLoss) return MoveQuality.theory;
    final opponentLoss = beforeOpponent == null ? 0.0 : winBefore - winPercent(sign * beforeOpponent.cp);
    final opponentErred = opponentLoss >= opponentErrorLoss;

    if (_sameMove(move.uci, before.bestUci) || loss < perfectLoss) {
      if (move.sacrifice && winAfter >= 50 && winBefore <= geniusMaxWin) return MoveQuality.genius;
      final second = before.secondCp;
      final onlyMove = second != null && winBefore - winPercent(sign * second) >= onlyMoveGap;
      if (onlyMove) return opponentErred ? MoveQuality.great : MoveQuality.onlyMove;
      return MoveQuality.perfect;
    }
    if (opponentErred && loss >= missLoss) {
      final winBeforeError = winPercent(sign * beforeOpponent!.cp);
      if (winAfter >= winBeforeError - missLoss) return MoveQuality.miss;
    }
    if (loss < veryGoodLoss) return MoveQuality.veryGood;
    if (loss < decentLoss) return MoveQuality.decent;
    if (loss < impreciseLoss) return MoveQuality.imprecise;
    if (loss < mistakeLoss) return MoveQuality.mistake;
    return MoveQuality.blunder;
  }

  /// Qualité de chacun des coups du joueur [white] ([positions] : une
  /// évaluation par position de [replay]).
  static List<MoveQuality?> classifyGame(GameReplay replay, List<PositionAnalysis> positions, {required bool white}) => [
        for (var ply = white ? 0 : 1; ply < replay.moves.length; ply += 2)
          classify(
            before: positions[ply],
            after: positions[ply + 1],
            beforeOpponent: ply > 0 ? positions[ply - 1] : null,
            white: white,
            move: replay.moves[ply],
          ),
      ];

  /// Même coup, le roque pouvant être noté « le roi prend sa tour »
  /// (Lichess : `e1h1`).
  static bool _sameMove(String played, String? best) {
    if (best == null) return false;
    if (played == best) return true;
    const castles = {'e1h1': 'e1g1', 'e1a1': 'e1c1', 'e8h8': 'e8g8', 'e8a8': 'e8c8'};
    return castles[best] == played;
  }

  static const Map<String, int> _values = {'p': 1, 'n': 3, 'b': 3, 'r': 5, 'q': 9, 'k': 0};

  /// Rejoue [moveText] (PGN chess.com) depuis la position initiale, jusqu'au
  /// premier coup illisible ; null si aucun coup n'est lisible.
  static GameReplay? replay(String moveText) {
    final sans = GamePhaseService.firstMoves(moveText, plies: 1 << 20);
    if (sans == null) return null;
    final board = Chess();
    final fens = <String>[board.fen];
    final moves = <ReplayedMove>[];
    for (final san in sans) {
      final legal = board.generate_moves();
      final move = OpeningImprovementService.findSan(board, san);
      if (move == null) break;
      final fenBefore = board.fen;
      board.move(move);
      final promotion = move.promotion?.name ?? '';
      moves.add(ReplayedMove(
        fenBefore: fenBefore,
        uci: '${move.fromAlgebraic}${move.toAlgebraic}$promotion',
        legalMoves: legal.length,
        sacrifice: _isSacrifice(board, move),
      ));
      fens.add(board.fen);
    }
    if (moves.isEmpty) return null;
    int? finalCp;
    if (board.in_checkmate) {
      // Le camp au trait est mat.
      finalCp = board.turn == Color.WHITE ? -PositionEval.mateCp : PositionEval.mateCp;
    } else if (board.in_stalemate || board.insufficient_material) {
      finalCp = 0;
    }
    return GameReplay(fens, moves, finalCp);
  }

  /// [move] vient d'être joué sur [board] : la pièce arrivée laisse-t-elle
  /// au moins 2 points de matériel à l'adversaire s'il la prend (en tenant
  /// compte de la reprise si elle est défendue) ?
  static bool _isSacrifice(Chess board, Move move) {
    final moved = _values[(move.promotion ?? move.piece).name]!;
    if (moved < 3) return false;
    final captured = move.captured == null ? 0 : _values[move.captured!.name]!;
    int? cheapestAttacker;
    for (final reply in board.generate_moves()) {
      if (reply.to != move.to) continue;
      final value = _values[reply.piece.name]!;
      if (cheapestAttacker == null || value < cheapestAttacker) cheapestAttacker = value;
    }
    if (cheapestAttacker == null) return false;
    final defended = board.attacked(move.color, move.to);
    final given = moved - captured - (defended ? cheapestAttacker : 0);
    return given >= 2;
  }
}
