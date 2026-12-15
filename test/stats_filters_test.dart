import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/viewmodels/stats_filter_viewmodel.dart';
import 'package:chess_stats_pwa/widgets/stats_filter_selectors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  Future<(TimeClassViewModel, PlayerColorViewModel)> pump(WidgetTester tester, Locale locale) async {
    final timeClass = TimeClassViewModel();
    final color = PlayerColorViewModel();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: timeClass),
        ChangeNotifierProvider.value(value: color),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Column(children: [TimeClassSelector(), PlayerColorSelector()])),
      ),
    ));
    return (timeClass, color);
  }

  testWidgets('cadence et couleur en français, choix transmis aux filtres communs', (tester) async {
    final (timeClass, color) = await pump(tester, const Locale('fr'));
    expect(find.text('Toutes'), findsOneWidget);
    expect(find.text('Les deux'), findsOneWidget);

    await tester.tap(find.text('Blitz'));
    await tester.tap(find.text('Noirs'));
    await tester.pump();
    expect(timeClass.timeClass, 'blitz');
    expect(color.color, 'black');
  });

  testWidgets('libellés anglais', (tester) async {
    await pump(tester, const Locale('en'));
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Both'), findsOneWidget);
    expect(find.text('White'), findsOneWidget);
  });

  testWidgets('parties classées par défaut, toutes sur demande', (tester) async {
    final rated = RatedFilterViewModel();
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: rated,
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: RatedSelector()),
      ),
    ));
    expect(rated.ratedOnly, isTrue);
    expect(find.text('Parties classées'), findsOneWidget);

    await tester.tap(find.text('Toutes les parties'));
    await tester.pump();
    expect(rated.ratedOnly, isFalse);
  });

  testWidgets("axes d'amélioration : cadence analysée affichée, « Toutes » grisé", (tester) async {
    final timeClass = TimeClassViewModel();
    final games = [
      for (var i = 0; i < 3; i++)
        CountryGame(
          opponent: 'x',
          timeClass: i == 0 ? 'rapid' : 'blitz',
          result: 'win',
          playerColor: 'white',
          opening: 'Sicilian',
          rated: true,
          endTime: DateTime.utc(2026, 11, 20 + i),
        ),
    ];
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: timeClass,
      child: MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: TimeClassSelector(improvementGames: games)),
      ),
    ));
    // Choix affiché comme sélectionné : texte sur la pastille (onSecondaryContainer).
    bool selected(String label) =>
        tester.widget<Text>(find.text(label)).style?.color ==
        Theme.of(tester.element(find.text(label))).colorScheme.onSecondaryContainer;
    // Aucune cadence choisie : la plus jouée (Blitz) est affichée, sans changer le filtre.
    expect(selected('Blitz'), isTrue);
    expect(selected('Toutes'), isFalse);
    expect(timeClass.timeClass, isNull);

    await tester.tap(find.text('Toutes'));
    await tester.pump();
    expect(timeClass.timeClass, isNull);

    await tester.tap(find.text('Rapide'));
    await tester.pump();
    expect(timeClass.timeClass, 'rapid');
    expect(selected('Rapide'), isTrue);
  });

  test('par défaut : toutes cadences, les deux couleurs, toutes ouvertures', () {
    expect(TimeClassViewModel().timeClass, isNull);
    expect(PlayerColorViewModel().color, isNull);
    expect(OpeningFilterViewModel().opening, isNull);
  });
}
