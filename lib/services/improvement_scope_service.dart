import '../models/country_game.dart';
import '../models/stats_period.dart';
import 'opening_filter_service.dart';
import 'opening_improvement_service.dart';
import 'stats_period_service.dart';

/// Parties analysées par l'onglet « Axes d'amélioration » (cartes
/// « Améliorer son ouverture » et « Tes gaffes ») : parties classées des 3
/// derniers mois, filtrées par la cadence, la couleur et l'ouverture de la
/// page (la période et le choix « classées / toutes » ne s'appliquent pas).
typedef ImprovementScope = ({
  /// Cadence analysée : celle choisie, sinon la plus jouée ; null sans
  /// partie classée sur la période.
  String? timeClass,

  /// Couleur choisie (null = les deux).
  String? color,

  /// Ouverture retenue : celle choisie si elle a assez de parties
  /// ([ImprovementScopeService.minGames]), sinon null (toutes).
  String? opening,

  /// Parties retenues.
  List<CountryGame> games,
});

class ImprovementScopeService {
  /// Période analysée.
  static const StatsPeriod period = StatsPeriod.threeMonths;

  /// Nombre minimal de parties pour qu'une ouverture puisse être choisie.
  static const int minGames = 5;

  /// Parties classées de la période parmi [games] (toutes celles chargées).
  static List<CountryGame> periodGames(List<CountryGame> games, DateTime now) =>
      StatsPeriodService.filter(games, period, now, ratedOnly: true);

  /// Cadence analysée parmi [periodGames] : [selected], sinon la plus jouée.
  static String? timeClass(List<CountryGame> periodGames, String? selected) =>
      selected ?? OpeningImprovementService.mainTimeClass(periodGames);

  /// Vrai si le choix d'ouverture [selection] (famille ou
  /// [OpeningFilterService.others]) a au moins [minGames] parties dans
  /// [options] (voir [OpeningFilterService.options]).
  static bool hasEnoughGames(List<OpeningOption> options, String selection) {
    final games = selection == OpeningFilterService.others
        ? options.skip(OpeningFilterService.topCount).fold<int>(0, (sum, option) => sum + option.games)
        : options.where((option) => option.family == selection).fold<int>(0, (sum, option) => sum + option.games);
    return games >= minGames;
  }

  /// Parties analysées parmi [games] (toutes celles chargées) pour les
  /// filtres choisis.
  static ImprovementScope select(
    List<CountryGame> games,
    DateTime now, {
    String? timeClass,
    String? color,
    String? opening,
  }) {
    final inPeriod = periodGames(games, now);
    final analysed = ImprovementScopeService.timeClass(inPeriod, timeClass);
    if (analysed == null) return (timeClass: null, color: color, opening: null, games: const []);
    final options = OpeningFilterService.options(inPeriod, timeClass: analysed, color: color);
    final kept = opening != null && hasEnoughGames(options, opening) ? opening : null;
    final others = OpeningFilterService.otherFamilies(options);
    return (
      timeClass: analysed,
      color: color,
      opening: kept,
      games: [
        for (final game in inPeriod)
          if (game.timeClass == analysed &&
              (color == null || game.playerColor == color) &&
              OpeningFilterService.matches(game, kept, others))
            game
      ],
    );
  }
}
