import '../models/country_game.dart';

/// Pays des adversaires, ajoutés aux parties après leur affichage : la page
/// des stats s'affiche sans les attendre, seule la carte des pays en a
/// besoin (voir PlayerGamesViewModel.countryGamesIn).
class OpponentCountryService {
  /// Adversaires dont le pays manque (absent de la partie et de [known],
  /// clé → code pays) : clé ([CountryGame.opponentKey]) → pseudo, pour
  /// interroger chess.com. Pour un adversaire qui a changé de pseudo, celui
  /// de sa partie la plus récente : l'ancien n'existe plus sur chess.com.
  static Map<String, String> missingOpponents(Iterable<CountryGame> games, Map<String, String> known) {
    final latest = <String, CountryGame>{};
    for (final game in games) {
      if (game.country != null || known.containsKey(game.opponentKey)) continue;
      final previous = latest[game.opponentKey];
      final newer = previous == null ||
          (game.endTime != null && (previous.endTime == null || game.endTime!.isAfter(previous.endTime!)));
      if (newer) latest[game.opponentKey] = game;
    }
    return latest.map((key, game) => MapEntry(key, game.opponent));
  }

  /// [games] avec le pays de chaque adversaire, pris dans [known] (clé
  /// [CountryGame.opponentKey]) quand la partie ne l'a pas ; null s'il en
  /// manque encore un.
  static List<CountryGame>? withCountries(List<CountryGame> games, Map<String, String> known) {
    final result = <CountryGame>[];
    for (final game in games) {
      if (game.country != null) {
        result.add(game);
        continue;
      }
      final country = known[game.opponentKey];
      if (country == null) return null;
      result.add(game.withCountry(country));
    }
    return result;
  }
}
