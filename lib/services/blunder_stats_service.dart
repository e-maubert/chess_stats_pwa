import '../models/blunder.dart';
import '../models/country_game.dart';

/// Une gaffe et la partie où elle a été faite.
typedef GameBlunder = ({CountryGame game, Blunder blunder});

/// Bilan des gaffes d'un ensemble de parties analysées.
class BlunderStats {
  /// Parties analysées.
  final int games;

  /// Gaffes, de la plus récente à la plus ancienne.
  final List<GameBlunder> blunders;

  const BlunderStats(this.games, this.blunders);

  int get total => blunders.length;

  /// Gaffes par catégorie de coût, de la plus fréquente à la moins
  /// fréquente (sans les catégories vides ; « autre » en dernier).
  List<(BlunderCost, List<GameBlunder>)> get byCost => _grouped(
        BlunderCost.values,
        (b) => b.blunder.cost,
        last: BlunderCost.other,
      );

  /// Gaffes par motif reconnu, du plus fréquent au moins fréquent.
  List<(BlunderMotif, List<GameBlunder>)> get byMotif => _grouped(BlunderMotif.values, (b) => b.blunder.motif);

  /// Gaffes par phase, dans l'ordre de la partie (toutes les phases, même
  /// vides).
  Map<GamePhase, List<GameBlunder>> get byPhase => {
        for (final phase in GamePhase.values) phase: blunders.where((b) => b.blunder.phase == phase).toList(),
      };

  /// Gaffes dont la pendule est connue.
  int get timed => blunders.where((b) => b.blunder.clock != null).length;

  /// Gaffes faites pressé par le temps ([BlunderStatsService.underTimePressure]).
  List<GameBlunder> get underTimePressure =>
      blunders.where((b) => BlunderStatsService.underTimePressure(b.blunder, b.game)).toList();

  /// Gaffes qui ont lâché une position gagnante.
  List<GameBlunder> get thrownWins => blunders.where((b) => b.blunder.thrownWin).toList();

  List<(T, List<GameBlunder>)> _grouped<T>(List<T> values, T? Function(GameBlunder) of, {T? last}) {
    final groups = [
      for (final value in values) (value, blunders.where((b) => of(b) == value).toList()),
    ].where((group) => group.$2.isNotEmpty).toList();
    groups.sort((a, b) {
      if (a.$1 == last) return 1;
      if (b.$1 == last) return -1;
      return b.$2.length.compareTo(a.$2.length);
    });
    return groups;
  }
}

class BlunderStatsService {
  /// Part du temps initial en dessous de laquelle le joueur est pressé par
  /// le temps.
  static const double timePressureShare = 0.1;

  /// Seuil (secondes) quand le temps initial est inconnu.
  static const double defaultTimePressure = 10;

  /// La gaffe [blunder] de [game] a été jouée avec moins de 10 % du temps
  /// initial (ou moins de 10 s s'il est inconnu) ; faux sans pendule.
  static bool underTimePressure(Blunder blunder, CountryGame game) {
    final clock = blunder.clock;
    if (clock == null) return false;
    final base = game.baseTime;
    return clock < (base == null ? defaultTimePressure : base * timePressureShare);
  }

  /// Bilan des gaffes de [analysed] (partie → ses gaffes), parties de la
  /// plus récente à la plus ancienne, gaffes dans l'ordre de la partie.
  static BlunderStats summarize(Map<CountryGame, List<Blunder>> analysed) {
    final games = analysed.keys.toList()
      ..sort((a, b) => (b.endTime ?? DateTime(0)).compareTo(a.endTime ?? DateTime(0)));
    return BlunderStats(games.length, [
      for (final game in games)
        for (final blunder in analysed[game]!) (game: game, blunder: blunder),
    ]);
  }
}
