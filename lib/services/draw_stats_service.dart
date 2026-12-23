import '../models/country_game.dart';

/// Raison d'une partie nulle.
enum DrawCause {
  repetition,
  agreement,
  stalemate,

  /// Le joueur est tombé au temps, mais l'adversaire n'avait plus de quoi
  /// mater.
  playerOutOfTime,

  /// L'adversaire est tombé au temps, mais le joueur n'avait plus de quoi
  /// mater.
  opponentOutOfTime,
  insufficientMaterial,
  fiftyMoves,
  other,
}

/// Parties nulles réparties par raison.
class DrawStats {
  /// Toutes les parties, nulles ou non.
  final int games;
  final Map<DrawCause, int> _counts;

  const DrawStats(this.games, this._counts);

  int get draws => _counts.values.fold(0, (sum, count) => sum + count);

  /// Part des nulles parmi toutes les parties, de 0 à 1.
  double get drawRate => games == 0 ? 0 : draws / games;

  /// Raisons rencontrées, de la plus fréquente à la moins fréquente (à
  /// égalité, dans l'ordre de [DrawCause]).
  List<({DrawCause cause, int count})> get causes {
    final result = [
      for (final cause in DrawCause.values)
        if ((_counts[cause] ?? 0) > 0) (cause: cause, count: _counts[cause]!),
    ];
    return result
      ..sort((a, b) => a.count != b.count ? b.count.compareTo(a.count) : a.cause.index.compareTo(b.cause.index));
  }
}

/// Raison des parties nulles, lue dans le résultat chess.com.
class DrawStatsService {
  /// Raison d'une nulle à partir du résultat chess.com du joueur (le même
  /// pour les deux joueurs) et de la position finale [fen] : quand le temps
  /// est écoulé, elle dit qui devait jouer, donc qui est tombé au temps.
  static DrawCause drawCause(String? chessComResult, {String? fen, required bool isWhite}) => switch (chessComResult) {
        'repetition' => DrawCause.repetition,
        'agreed' => DrawCause.agreement,
        'stalemate' => DrawCause.stalemate,
        'timevsinsufficient' => _outOfTime(fen, isWhite),
        'insufficient' => DrawCause.insufficientMaterial,
        '50move' => DrawCause.fiftyMoves,
        _ => DrawCause.other,
      };

  static DrawCause _outOfTime(String? fen, bool isWhite) {
    final fields = fen?.split(' ') ?? const <String>[];
    return switch (fields.length > 1 ? fields[1] : null) {
      'w' => isWhite ? DrawCause.playerOutOfTime : DrawCause.opponentOutOfTime,
      'b' => isWhite ? DrawCause.opponentOutOfTime : DrawCause.playerOutOfTime,
      _ => DrawCause.other,
    };
  }

  /// Nulles de [games] par raison, pour la cadence [timeClass] (null =
  /// toutes).
  static DrawStats aggregate(List<CountryGame> games, {String? timeClass}) {
    var total = 0;
    final counts = <DrawCause, int>{};
    for (final game in games) {
      if (timeClass != null && game.timeClass != timeClass) continue;
      total++;
      if (game.result != 'draw') continue;
      final cause = game.drawCause ?? DrawCause.other;
      counts[cause] = (counts[cause] ?? 0) + 1;
    }
    return DrawStats(total, counts);
  }
}
