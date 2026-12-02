import 'package:chess/chess.dart';

import '../models/blunder.dart';
import '../models/move_quality.dart';
import 'game_phase_service.dart';
import 'move_classification_service.dart';

/// Classe les gaffes du joueur d'une partie déjà analysée par le moteur :
/// ce qu'elles coûtent, le motif de la réponse de l'adversaire et le moment
/// (phase, pendule, partie gagnée lâchée). Sans moteur : la réponse qui
/// punit la gaffe est le meilleur coup de la position obtenue, déjà calculé.
class BlunderService {
  /// Chances de gain (%) à partir desquelles la position est gagnante.
  static const double winningPercent = 75;

  /// En dessous (après la gaffe), la partie gagnée est lâchée.
  static const double stillWinningPercent = 60;

  /// Matériel minimal perdu (points) pour parler de pièce perdue ou de
  /// mauvais échange.
  static const int minLoss = 2;

  static const Map<String, int> _values = {'p': 1, 'n': 3, 'b': 3, 'r': 5, 'q': 9, 'k': 0};

  /// Gaffes du joueur [white] ([qualities] : une qualité par coup du joueur,
  /// dans l'ordre de [MoveClassificationService.classifyGame]).
  static List<Blunder> find(
    GameReplay replay,
    List<PositionAnalysis> positions,
    List<MoveQuality?> qualities, {
    required bool white,
    GamePhases? phases,
  }) {
    final result = <Blunder>[];
    var index = 0;
    for (var ply = white ? 0 : 1; ply < replay.moves.length; ply += 2, index++) {
      if (index >= qualities.length || qualities[index] != MoveQuality.blunder) continue;
      result.add(describe(
        fenBefore: replay.fens[ply],
        fenAfter: replay.fens[ply + 1],
        ply: ply,
        uci: replay.moves[ply].uci,
        before: positions[ply],
        after: positions[ply + 1],
        white: white,
        phases: phases,
      ));
    }
    return result;
  }

  /// Une gaffe : le coup [uci] du joueur [white] mène de [fenBefore]
  /// (évaluée [before]) à [fenAfter] (évaluée [after], dont le meilleur coup
  /// est la réponse de l'adversaire).
  static Blunder describe({
    required String fenBefore,
    required String fenAfter,
    required int ply,
    required String uci,
    required PositionAnalysis before,
    required PositionAnalysis after,
    required bool white,
    GamePhases? phases,
  }) {
    final sign = white ? 1 : -1;
    final winBefore = MoveClassificationService.winPercent(sign * before.cp);
    final winAfter = MoveClassificationService.winPercent(sign * after.cp);
    final player = white ? Color.WHITE : Color.BLACK;
    final reply = after.bestUci;

    final afterBoard = Chess.fromFEN(fenAfter, check_validity: false);
    final played = _find(Chess.fromFEN(fenBefore, check_validity: false), uci);
    final replyMove = reply == null ? null : _find(afterBoard, reply);
    Chess? replied;
    if (replyMove != null) {
      replied = afterBoard.copy()..make_move(replyMove);
    }

    final motif = replyMove == null ? null : _motif(afterBoard, replied!, replyMove, player);
    final cost = _cost(
      before: before,
      after: after,
      sign: sign,
      winBefore: winBefore,
      uci: uci,
      played: played,
      afterBoard: afterBoard,
      replyMove: replyMove,
      replied: replied,
      motif: motif,
      player: player,
    );
    return Blunder(
      fen: fenBefore,
      ply: ply,
      uci: uci,
      bestUci: before.bestUci,
      replyUci: reply,
      cost: cost,
      // Dans un mauvais échange, la pièce reprise n'était pas « laissée en
      // prise » : c'est l'échange qui est mauvais.
      motif: cost == BlunderCost.badTrade && motif == BlunderMotif.hangingPiece ? null : motif,
      phase: phaseAt(ply, phases),
      clock: clockBefore(ply, phases),
      thrownWin: winBefore >= winningPercent && winAfter < stillWinningPercent,
    );
  }

  /// Temps dont disposait le joueur pour jouer le demi-coup [ply] : sa
  /// pendule après son coup précédent (celle après ce coup-ci compte déjà
  /// l'incrément) ; à son premier coup, celle après ce coup. null si
  /// inconnue.
  static double? clockBefore(int ply, GamePhases? phases) {
    if (phases == null) return null;
    final index = ply >= 2 ? ply - 2 : ply;
    return index < phases.clocks.length ? phases.clocks[index] : null;
  }

  /// Phase du demi-coup [ply] (compté à partir de 0).
  static GamePhase phaseAt(int ply, GamePhases? phases) {
    if (phases == null) return GamePhase.opening;
    final number = ply + 1;
    final endgame = phases.endgamePly;
    if (endgame != null && number > endgame) return GamePhase.endgame;
    final middlegame = phases.middlegamePly;
    if (middlegame != null && number > middlegame) return GamePhase.middlegame;
    return GamePhase.opening;
  }

  static BlunderCost _cost({
    required PositionAnalysis before,
    required PositionAnalysis after,
    required int sign,
    required double winBefore,
    required String uci,
    required Move? played,
    required Chess afterBoard,
    required Move? replyMove,
    required Chess? replied,
    required BlunderMotif? motif,
    required Color player,
  }) {
    if (after.mate && sign * after.cp < 0) return BlunderCost.mateAllowed;
    if (before.mate && sign * before.cp > 0) return BlunderCost.mateMissed;
    if (afterBoard.in_stalemate && winBefore >= winningPercent) return BlunderCost.stalemate;
    final best = before.bestUci;
    if (best != null && best.length == 5 && uci.length != 5) return BlunderCost.promotionMissed;
    if (replyMove == null || replied == null) return BlunderCost.other;

    // Mauvais échange : l'adversaire reprend la pièce qui vient de prendre.
    if (played != null && played.captured != null && replyMove.to == played.to) {
      final moved = _values[(played.promotion ?? played.piece).name]!;
      final taken = _values[played.captured!.name]!;
      final back = replied.attacked(player, replyMove.to) ? _values[replyMove.piece.name]! : 0;
      if (moved - taken - back >= minLoss) return BlunderCost.badTrade;
    }

    // Pièce prise par la réponse, sans reprise suffisante.
    final captured = replyMove.captured;
    if (captured != null) {
      final back = replied.attacked(player, replyMove.to) ? _values[(replyMove.promotion ?? replyMove.piece).name]! : 0;
      if (_values[captured.name]! - back >= minLoss) return _pieceCost(captured);
    }
    if (replyMove.promotion != null) return BlunderCost.promotionAllowed;

    // Fourchette : la plus grosse pièce attaquée (hors roi) sera perdue.
    if (motif == BlunderMotif.fork) {
      final target = forkLoss(_forkTargets(replied, replyMove, player));
      if (target != null) return _pieceCost(target);
    }
    return BlunderCost.other;
  }

  /// Pièce perdue sur une fourchette visant [targets] : avec le roi, la plus
  /// grosse des autres (le roi doit bouger) ; sans le roi, le joueur sauve
  /// la plus grosse et perd la deuxième. null si ce n'est pas au moins un
  /// cavalier ou un fou.
  static PieceType? forkLoss(List<PieceType> targets) {
    final pieces = targets.where((type) => type != PieceType.KING).toList()
      ..sort((a, b) => _values[b.name]!.compareTo(_values[a.name]!));
    final lost = targets.contains(PieceType.KING) ? pieces.firstOrNull : pieces.elementAtOrNull(1);
    return lost != null && _values[lost.name]! >= 3 ? lost : null;
  }

  static BlunderCost _pieceCost(PieceType type) => switch (type.name) {
        'q' => BlunderCost.queen,
        'r' => BlunderCost.rook,
        'n' || 'b' => BlunderCost.minorPiece,
        _ => BlunderCost.other,
      };

  static BlunderMotif? _motif(Chess afterBoard, Chess replied, Move reply, Color player) {
    if (replied.in_checkmate && _isBackRankMate(replied, reply, player)) return BlunderMotif.backRankMate;
    if (_forkTargets(replied, reply, player).length >= 2) return BlunderMotif.fork;
    if (reply.captured != null && _values[reply.captured!.name]! >= 3 && !afterBoard.attacked(player, reply.to)) {
      return BlunderMotif.hangingPiece;
    }
    return null;
  }

  /// Mat par une tour ou une dame sur la dernière rangée du joueur, son roi
  /// sur cette rangée et bloqué devant par ses propres pièces (pions).
  static bool _isBackRankMate(Chess board, Move reply, Color player) {
    final king = board.kings[player];
    final backRank = player == Color.WHITE ? Chess.RANK_1 : Chess.RANK_8;
    final mover = (reply.promotion ?? reply.piece).name;
    if (Chess.rank(king) != backRank || Chess.rank(reply.to) != backRank || (mover != 'r' && mover != 'q')) {
      return false;
    }
    // Les cases devant le roi sont toutes occupées par ses propres pièces.
    final forward = player == Color.WHITE ? -16 : 16;
    for (final side in [-1, 0, 1]) {
      final file = Chess.file(king) + side;
      if (file < 0 || file > 7) continue;
      final piece = board.board[king + forward + side];
      if (piece == null || piece.color != player) return false;
    }
    return true;
  }

  /// Cibles de la pièce qui vient de jouer [reply] (position [board], le
  /// joueur au trait) : le roi, ou une pièce plus chère que l'attaquant, ou
  /// une pièce (au moins un cavalier) non défendue.
  static List<PieceType> _forkTargets(Chess board, Move reply, Color player) {
    final attacker = _values[(reply.promotion ?? reply.piece).name]!;
    final probe = board.copy()..turn = Chess.swap_color(player);
    // Une cible par case (une promotion donne plusieurs coups vers la même).
    final targets = <int, PieceType>{};
    for (final move in probe.generate_moves({'square': Chess.algebraic(reply.to), 'legal': false})) {
      final target = move.captured;
      if (target == null) continue;
      final value = _values[target.name]!;
      if (target == PieceType.KING || value > attacker || (value >= 3 && !board.attacked(player, move.to))) {
        targets[move.to] = target;
      }
    }
    return targets.values.toList();
  }

  /// Notation algébrique (anglaise, ex. `Nxf6+`) du coup [uci] dans la
  /// position [fen] ; null s'il n'y est pas légal.
  static String? san(String fen, String uci) {
    final board = Chess.fromFEN(fen, check_validity: false);
    final move = _find(board, uci);
    return move == null ? null : board.move_to_san(move);
  }

  /// Position après le coup [uci] joué depuis [fen] ; null s'il n'y est pas
  /// légal.
  static String? fenAfter(String fen, String uci) {
    final board = Chess.fromFEN(fen, check_validity: false);
    final move = _find(board, uci);
    if (move == null) return null;
    board.make_move(move);
    return board.fen;
  }

  /// Coup [uci] dans [board] (roque noté « le roi prend sa tour » accepté),
  /// null s'il n'est pas légal.
  static Move? _find(Chess board, String uci) {
    const castles = {'e1h1': 'e1g1', 'e1a1': 'e1c1', 'e8h8': 'e8g8', 'e8a8': 'e8c8'};
    final moves = board.generate_moves();
    for (final candidate in [uci, if (castles[uci] != null) castles[uci]!]) {
      if (candidate.length < 4) continue;
      final from = candidate.substring(0, 2);
      final to = candidate.substring(2, 4);
      final promotion = candidate.length > 4 ? candidate[4] : null;
      for (final move in moves) {
        if (move.fromAlgebraic == from && move.toAlgebraic == to && move.promotion?.name == promotion) return move;
      }
    }
    return null;
  }
}
