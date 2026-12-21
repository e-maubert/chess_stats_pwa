import 'accuracy_profile.dart';
import 'move_quality.dart';

/// Ce que coûte une gaffe (une seule catégorie par gaffe, la plus parlante).
enum BlunderCost {
  /// L'adversaire peut mater.
  mateAllowed,

  /// Le joueur avait un mat et ne l'a pas joué.
  mateMissed,

  /// Partie gagnante transformée en pat.
  stalemate,

  /// Le joueur prend une pièce défendue et perd plus qu'il ne gagne.
  badTrade,

  /// Dame perdue au coup suivant.
  queen,

  /// Tour perdue au coup suivant.
  rook,

  /// Cavalier ou fou perdu au coup suivant.
  minorPiece,

  /// L'adversaire peut promouvoir un pion.
  promotionAllowed,

  /// Le joueur pouvait promouvoir un pion et ne l'a pas fait.
  promotionMissed,

  /// Rien d'immédiat : perte plus lointaine (positionnelle ou tactique
  /// plus longue).
  other,
}

/// Comment l'adversaire punit la gaffe (motif tactique de sa réponse) ;
/// une gaffe peut n'avoir aucun motif reconnu.
enum BlunderMotif {
  /// La réponse prend une pièce qui n'était pas défendue.
  hangingPiece,

  /// La réponse attaque deux cibles à la fois (roi et pièce, ou deux pièces
  /// qu'on ne peut pas toutes protéger).
  fork,

  /// Mat sur la dernière rangée, le roi bloqué par ses propres pions.
  backRankMate,
}

/// Phase de la partie au moment de la gaffe.
enum GamePhase { opening, middlegame, endgame }

/// Une gaffe du joueur, avec de quoi la montrer sur un échiquier et la
/// classer.
class Blunder {
  /// Position avant la gaffe (FEN), le joueur au trait.
  final String fen;

  /// Demi-coup de la gaffe, compté à partir de 0 (0 = premier coup des
  /// blancs).
  final int ply;

  /// Coup joué (UCI).
  final String uci;

  /// Meilleur coup qu'il fallait jouer (UCI), null si inconnu.
  final String? bestUci;

  /// Réponse de l'adversaire qui punit la gaffe (UCI), null si inconnue.
  final String? replyUci;

  final BlunderCost cost;
  final BlunderMotif? motif;
  final GamePhase phase;

  /// Temps dont disposait le joueur pour jouer la gaffe, en secondes (sa
  /// pendule après son coup précédent ; null si la pendule est absente,
  /// ex. parties par correspondance).
  final double? clock;

  /// La position était gagnante avant la gaffe et ne l'est plus après.
  final bool thrownWin;

  const Blunder({
    required this.fen,
    required this.ply,
    required this.uci,
    this.bestUci,
    this.replyUci,
    required this.cost,
    this.motif,
    required this.phase,
    this.clock,
    this.thrownWin = false,
  });

  Map<String, dynamic> toJson() => {
        'fen': fen,
        'ply': ply,
        'uci': uci,
        if (bestUci != null) 'best': bestUci,
        if (replyUci != null) 'reply': replyUci,
        'cost': cost.name,
        if (motif != null) 'motif': motif!.name,
        'phase': phase.name,
        if (clock != null) 'clock': clock,
        if (thrownWin) 'thrownWin': true,
      };

  /// null si l'enregistrement est illisible.
  static Blunder? fromJson(Map<String, dynamic> json) {
    final cost = BlunderCost.values.asNameMap()[json['cost']];
    final phase = GamePhase.values.asNameMap()[json['phase']];
    final fen = json['fen'];
    final uci = json['uci'];
    final ply = json['ply'];
    if (cost == null || phase == null || fen is! String || uci is! String || ply is! int) return null;
    return Blunder(
      fen: fen,
      ply: ply,
      uci: uci,
      bestUci: json['best'] as String?,
      replyUci: json['reply'] as String?,
      cost: cost,
      motif: BlunderMotif.values.asNameMap()[json['motif']],
      phase: phase,
      clock: (json['clock'] as num?)?.toDouble(),
      thrownWin: json['thrownWin'] == true,
    );
  }
}

/// Résultat de l'analyse d'une partie : qualité de chaque coup du joueur
/// (comptes), détail de ses gaffes et précision des coups des deux camps.
class GameMoveAnalysis {
  final MoveQualityCounts counts;
  final List<Blunder> blunders;

  /// Précision des coups des deux camps (profil du joueur) ; null pour une
  /// analyse gardée avant son ajout.
  final GameAccuracy? accuracy;

  /// Qualité des coups de l'adversaire dans la même partie ; null pour une
  /// analyse gardée avant son ajout.
  final MoveQualityCounts? opponentCounts;

  const GameMoveAnalysis(this.counts, [this.blunders = const [], this.accuracy, this.opponentCounts]);
}
