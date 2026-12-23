import 'blunder_service.dart';
import 'draw_stats_service.dart';
import 'move_classification_service.dart';

/// Ce que vaut une nulle pour le joueur, d'après la position en fin de
/// partie : perdante (défaite évitée), équilibrée ou gagnante (victoire
/// manquée).
enum DrawOutcome { defeatAvoided, balanced, winMissed }

/// Bilan des nulles : nombre de chaque [DrawOutcome], nulles encore à juger
/// ([pending]) et impossibles à juger ([unknown]).
class DrawBalance {
  final Map<DrawOutcome, int> counts;
  final int pending;
  final int unknown;

  const DrawBalance({required this.counts, this.pending = 0, this.unknown = 0});

  int count(DrawOutcome outcome) => counts[outcome] ?? 0;

  /// Nulles jugées.
  int get judged => counts.values.fold(0, (sum, count) => sum + count);

  /// Part de [outcome] parmi les nulles jugées, de 0 à 1.
  double rate(DrawOutcome outcome) => judged == 0 ? 0 : count(outcome) / judged;
}

/// Juge les parties nulles : par une règle quand la raison suffit, sinon en
/// évaluant une seule position par partie.
class DrawOutcomeService {
  /// Valeur connue sans moteur ; null s'il faut évaluer la position.
  ///
  /// Temps écoulé : celui qui n'a plus de quoi mater a forcément moins de
  /// matériel que celui qui est tombé au temps ; ce dernier laisse filer son
  /// avantage, l'autre évite la défaite. Matériel insuffisant des deux
  /// côtés : personne ne pouvait plus gagner.
  static DrawOutcome? fromCause(DrawCause? cause) => switch (cause) {
        DrawCause.opponentOutOfTime => DrawOutcome.defeatAvoided,
        DrawCause.playerOutOfTime => DrawOutcome.winMissed,
        DrawCause.insufficientMaterial => DrawOutcome.balanced,
        _ => null,
      };

  /// Position (FEN) à évaluer pour juger une nulle ; null si elle est
  /// inutile ([fromCause]) ou inconnue. [finalFen] : dernière position ;
  /// [moveText] : coups de la partie.
  ///
  /// Un pat vaut toujours zéro : on prend la position avant le dernier coup.
  /// Sinon la position finale, compteur des 50 coups remis à zéro pour que
  /// le moteur juge les pièces et non la règle.
  static String? position(DrawCause cause, {String? finalFen, String? moveText}) {
    if (fromCause(cause) != null || finalFen == null) return null;
    final fields = finalFen.split(' ');
    if (fields.length < 4) return null;
    if (cause == DrawCause.stalemate) {
      final replay = moveText == null ? null : MoveClassificationService.replay(moveText);
      // Coups lus jusqu'au bout seulement.
      if (replay == null || replay.fens.last.split(' ').first != fields.first) return null;
      return replay.moves.last.fenBefore;
    }
    return '${fields.take(4).join(' ')} 0 1';
  }

  /// Valeur de la nulle pour le joueur ([white] : il a les blancs) d'après
  /// l'évaluation [cp] de la position (centipions, point de vue des blancs) :
  /// mêmes seuils que les gaffes en position gagnante.
  static DrawOutcome fromEval(int cp, {required bool white}) {
    final win = MoveClassificationService.winPercent(white ? cp : -cp);
    if (win >= BlunderService.winningPercent) return DrawOutcome.winMissed;
    if (win <= 100 - BlunderService.winningPercent) return DrawOutcome.defeatAvoided;
    return DrawOutcome.balanced;
  }
}
