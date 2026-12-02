import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/services/improvement_scope_service.dart';
import 'package:chess_stats_pwa/services/opening_filter_service.dart';
import 'package:chess_stats_pwa/viewmodels/blunder_stats_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

final _now = DateTime.utc(2026, 11, 26);

CountryGame _game(
  String opening, {
  String timeClass = 'blitz',
  String color = 'white',
  int daysAgo = 1,
  bool rated = true,
}) =>
    CountryGame(
      opponent: 'x',
      timeClass: timeClass,
      result: 'win',
      playerColor: color,
      opening: opening,
      rated: rated,
      endTime: _now.subtract(Duration(days: daysAgo)),
    );

List<CountryGame> _many(String opening, int count, {String timeClass = 'blitz', String color = 'white'}) =>
    [for (var i = 0; i < count; i++) _game(opening, timeClass: timeClass, color: color, daysAgo: i + 1)];

void main() {
  // Blitz (cadence la plus jouée) : Sicilienne 6 (blancs), Française 5
  // (noirs), Espagnole 4 ; rapide : Sicilienne 5.
  final games = [
    ..._many('Sicilian-Defense-Najdorf', 6),
    ..._many('French-Defense', 5, color: 'black'),
    ..._many('Ruy-Lopez', 4),
    ..._many('Sicilian-Defense', 5, timeClass: 'rapid'),
    _game('Ruy-Lopez', daysAgo: 100),
    _game('Ruy-Lopez', rated: false),
  ];

  group('ImprovementScopeService.select', () {
    test('sans filtre : cadence la plus jouée, parties classées sur 3 mois', () {
      final scope = ImprovementScopeService.select(games, _now);
      expect(scope.timeClass, 'blitz');
      expect(scope.games, hasLength(15));
    });

    test('cadence, couleur et ouverture choisies', () {
      final rapid = ImprovementScopeService.select(games, _now, timeClass: 'rapid');
      expect(rapid.games, hasLength(5));

      final black = ImprovementScopeService.select(games, _now, color: 'black');
      expect(black.games.every((g) => g.playerColor == 'black'), isTrue);
      expect(black.games, hasLength(5));

      final sicilian = ImprovementScopeService.select(games, _now, opening: 'Sicilian-Defense');
      expect(sicilian.opening, 'Sicilian-Defense');
      expect(sicilian.games, hasLength(6));
    });

    test('ouverture jouée moins de 5 fois : ignorée', () {
      final ruy = ImprovementScopeService.select(games, _now, opening: 'Ruy-Lopez');
      expect(ruy.opening, isNull);
      expect(ruy.games, hasLength(15));

      // 5 parties en blitz, mais aucune avec les blancs.
      final french = ImprovementScopeService.select(games, _now, color: 'white', opening: 'French-Defense');
      expect(french.opening, isNull);
    });

    test('aucune partie classée : pas de cadence', () {
      final scope = ImprovementScopeService.select([_game('Ruy-Lopez', rated: false)], _now);
      expect(scope.timeClass, isNull);
      expect(scope.games, isEmpty);
    });
  });

  test('hasEnoughGames : seuil de 5 parties, « Autres » additionnées', () {
    final options = OpeningFilterService.options([
      ..._many('A-A', 9),
      ..._many('B-B', 8),
      ..._many('C-C', 7),
      ..._many('D-D', 6),
      ..._many('E-E', 5),
      ..._many('F-F', 3),
      ..._many('G-G', 2),
    ]);
    expect(ImprovementScopeService.hasEnoughGames(options, 'E-E'), isTrue);
    expect(ImprovementScopeService.hasEnoughGames(options, 'F-F'), isFalse);
    expect(ImprovementScopeService.hasEnoughGames(options, 'Z-Z'), isFalse);
    expect(ImprovementScopeService.hasEnoughGames(options, OpeningFilterService.others), isTrue);
  });

  test('gaffes : dernières parties de la couleur et de l\'ouverture choisies', () {
    final (timeClass, targets) = BlunderStatsViewModel.select(games, _now, opening: 'French-Defense');
    expect(timeClass, 'blitz');
    expect(targets, hasLength(5));
    expect(targets.first.endTime!.isAfter(targets.last.endTime!), isTrue);
  });
}
