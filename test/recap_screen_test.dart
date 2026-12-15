import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/screens/recap_screen.dart';
import 'package:chess_stats_pwa/services/game_repository.dart';
import 'package:chess_stats_pwa/services/game_store.dart';
import 'package:chess_stats_pwa/services/monthly_games_source.dart';
import 'package:chess_stats_pwa/widgets/rating_curve.dart';
import 'package:chess_stats_pwa/widgets/story_slides.dart';
import 'package:chess_stats_pwa/widgets/activity_calendar.dart';
import 'package:chess_stats_pwa/widgets/hour_dial.dart';
import 'package:chess_stats_pwa/widgets/result_badges.dart';
import 'package:chess_stats_pwa/widgets/stat_tiles.dart';
import 'package:chess_stats_pwa/widgets/streak_ladder.dart';
import 'package:chess_stats_pwa/widgets/time_class_roulette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _EmptySource implements MonthlyGamesSource {
  @override
  Future<Map<YearMonth, List<CountryGame>>> fetchMonths(String username, List<YearMonth> months) async =>
      {for (final month in months) month: const []};
}

final _now = DateTime.utc(2026, 11, 19, 12);

CountryGame _game(
  String result,
  int daysAgo, {
  String opponent = 'x',
  bool rated = true,
  String color = 'white',
  int rating = 1500,
  int? opponentRating,
  String? url,
}) =>
    CountryGame(
      opponent: opponent,
      timeClass: 'blitz',
      result: result,
      playerColor: color,
      opening: 'Italian-Game',
      lossCause: result == 'loss' ? 'timeout' : null,
      rating: rating,
      opponentRating: opponentRating,
      rated: rated,
      url: url,
      endTime: _now.subtract(Duration(days: daysAgo)),
    );

Future<void> _pump(WidgetTester tester, List<CountryGame> games, {Widget? home}) async {
  final repository = GameRepository(
    store: GameStore(newDatabaseFactoryMemory()),
    source: _EmptySource(),
    now: () => _now,
  );
  await tester.pumpWidget(Provider.value(
    value: repository,
    child: MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home ?? RecapScreen(username: 'hikaru', games: games, upToDate: true, loadProfile: (_) async => null),
    ),
  ));
  await tester.pumpAndSettle();
}

Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Suivant'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('diapositives du général au détail, sur les 30 derniers jours', (tester) async {
    await _pump(tester, [
      _game('win', 1, opponent: 'Bob'),
      _game('win', 2, opponent: 'Bob'),
      _game('loss', 3),
      _game('draw', 4),
      // Hors des 30 derniers jours, ou non classée : ignorée.
      _game('loss', 40),
      _game('loss', 5, rated: false),
    ]);

    expect(find.text('hikaru, voici tes 30 derniers jours'), findsOneWidget);
    await _next(tester);
    expect(find.text('Parties jouées'), findsOneWidget);
    // Le compteur, et la tuile des jours d'affilée (4 jours de suite).
    expect(find.text('4'), findsNWidgets(2));
    expect(find.text('Tranquille : une partie de temps en temps.'), findsOneWidget);
    await _next(tester);
    expect(find.text('Tes résultats'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^50\s%$')), findsOneWidget);
    expect(find.text('de parties gagnées'), findsOneWidget);
    expect(find.text('2 victoires'), findsOneWidget);
    expect(find.text('1 nulle'), findsOneWidget);
    expect(find.text('1 défaite'), findsOneWidget);
    expect(find.text('Plus de victoires que de défaites : bien joué !'), findsOneWidget);
    await _next(tester);
    expect(find.text('Ta cadence préférée'), findsOneWidget);
    await _next(tester);
    expect(find.text('Plus longue série de victoires'), findsOneWidget);

    // Un seul adversaire affronté plusieurs fois (Bob) ; pas assez de
    // parties par ouverture pour un point faible. Puis l'invitation aux
    // stats.
    final slides = tester.widget<StorySlides>(find.byType(StorySlides)).slides;
    expect(slides.map((s) => s.label), contains('Ton adversaire le plus fréquent'));
    expect(slides.map((s) => s.label), isNot(contains("L'ouverture qui te résiste")));
    expect(slides.last.value, 'Envie d\'aller plus loin ?');
  });

  testWidgets('seulement des parties non classées : bilan sur toutes', (tester) async {
    await _pump(tester, [_game('win', 1, rated: false), _game('loss', 2, rated: false)]);
    await _next(tester);
    expect(find.text('Parties jouées'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('sans partie récente : une seule diapositive vers les stats', (tester) async {
    await _pump(tester, [_game('win', 45)]);

    expect(find.text('Aucune partie ces 30 derniers jours'), findsOneWidget);
    expect(find.text('Voir toutes les stats'), findsOneWidget);
    expect(tester.widget<StorySlides>(find.byType(StorySlides)).slides, hasLength(1));
  });

  testWidgets('appuis rapides : chacun avance d\'une diapositive', (tester) async {
    await _pump(tester, [_game('win', 1), _game('win', 2)]);

    await tester.tap(find.byTooltip('Suivant'));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tap(find.byTooltip('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Tes résultats'), findsOneWidget);
  });

  testWidgets('bilan revu depuis les stats : « Passer » y ramène', (tester) async {
    await _pump(
      tester,
      const [],
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RecapScreen(username: 'hikaru', games: [_game('win', 1)], upToDate: true, replay: true),
            ),
          ),
          child: const Text('page des stats'),
        ),
      ),
    );
    await tester.tap(find.text('page des stats'));
    await tester.pumpAndSettle();
    expect(find.byType(RecapScreen), findsOneWidget);

    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();
    expect(find.byType(RecapScreen), findsNothing);
    expect(find.text('page des stats'), findsOneWidget);
  });

  testWidgets('photo absente : initiale du pseudo sur la 1re diapositive', (tester) async {
    await _pump(tester, [_game('win', 1)]);
    expect(find.text('H'), findsOneWidget);
    expect(find.bySemanticsLabel('Photo de profil de hikaru'), findsOneWidget);
  });

  testWidgets('ouvertures fétiches : seulement les couleurs assez jouées', (tester) async {
    List<StorySlide> slidesOf(WidgetTester tester) => tester.widget<StorySlides>(find.byType(StorySlides)).slides;

    // Assez de parties avec les blancs seulement : une colonne.
    await _pump(tester, [for (var i = 1; i <= 3; i++) _game('win', i), _game('win', 4, color: 'black')]);
    final slide = slidesOf(tester).firstWhere((s) => s.label == 'Tes ouvertures fétiches');
    expect((slide.highlight! as Row).children.whereType<Flexible>(), hasLength(1));
    expect(slide.value, isNull);
  });

  testWidgets('ouvertures fétiches : aucune couleur assez jouée, pas de diapositive', (tester) async {
    await _pump(tester, [_game('win', 1), _game('win', 2, color: 'black')]);
    final slides = tester.widget<StorySlides>(find.byType(StorySlides)).slides;
    expect(slides.map((s) => s.label), isNot(contains('Tes ouvertures fétiches')));
  });

  testWidgets('cadence : roulette arrêtée sur la plus jouée, courbe et variation', (tester) async {
    await _pump(tester, [
      _game('win', 3, rating: 1500),
      _game('win', 2, rating: 1520),
      _game('win', 1, rating: 1545),
    ]);
    for (var i = 0; i < 3; i++) {
      await _next(tester);
    }
    expect(find.text('Ta cadence préférée'), findsOneWidget);
    expect(find.byType(TimeClassRoulette), findsOneWidget);
    expect(find.byType(RatingCurve), findsOneWidget);
    expect(find.text('Classement : +45 sur le mois'), findsOneWidget);
    expect(find.text('1545'), findsOneWidget);
  });

  testWidgets('cadence sans parties classées : niveau des adversaires', (tester) async {
    await _pump(tester, [
      _game('win', 2, rated: false, opponentRating: 1180),
      _game('loss', 1, rated: false, opponentRating: 1320),
    ]);
    final slide = tester
        .widget<StorySlides>(find.byType(StorySlides))
        .slides
        .firstWhere((s) => s.label == 'Ta cadence préférée');
    expect(slide.highlight, isNull);
    expect(slide.details, contains('Tu affrontes des joueurs autour de 1250'));
    expect(slide.details, contains('Ton adversaire le plus fort : 1320'));
  });

  testWidgets('série de victoires : paliers, dates et plus belle victoire', (tester) async {
    await _pump(tester, [
      _game('win', 3, opponent: 'Alice', opponentRating: 1700, url: 'https://www.chess.com/game/live/1'),
      _game('win', 2, opponent: 'Bob', opponentRating: 1400),
      _game('win', 1, opponent: 'Carl', opponentRating: 1450),
    ]);
    final slide = tester
        .widget<StorySlides>(find.byType(StorySlides))
        .slides
        .firstWhere((s) => s.label == 'Plus longue série de victoires');
    expect(slide.valueExtra, isA<StreakLadder>());
    // 3 victoires : palier 🎯, et 🔥 (5) à portée.
    expect(slide.caption, "victoires d'affilée. Dans le mille !");
    expect(slide.details, contains("Palier suivant : 🔥 à 5 victoires d'affilée"));
    expect(slide.details, contains('Et la série continue !'));
    expect(slide.details.first, startsWith('Du '));
    expect(slide.highlight, isNotNull);
  });

  testWidgets('une seule victoire : diapositive de la plus belle victoire', (tester) async {
    await _pump(tester, [_game('win', 2, opponent: 'Alice', opponentRating: 1700), _game('loss', 1)]);
    final labels = tester.widget<StorySlides>(find.byType(StorySlides)).slides.map((s) => s.label);
    expect(labels, contains('Adversaire le plus fort vaincu'));
    expect(labels, isNot(contains('Plus longue série de victoires')));
  });

  testWidgets('adversaire le plus fréquent sur 2 parties : face-à-face et verdict', (tester) async {
    await _pump(tester, [_game('win', 2, opponent: 'Bob'), _game('loss', 1, opponent: 'Bob')]);
    final slide = tester
        .widget<StorySlides>(find.byType(StorySlides))
        .slides
        .firstWhere((s) => s.label == 'Ton adversaire le plus fréquent');
    expect(slide.value, 'Bob');
    expect(slide.valueWidget, isNotNull);
    expect(slide.caption, 'Duel au coude-à-coude');
    expect(slide.details, ['2 parties ensemble']);
    expect(slide.highlight, isA<ResultBadges>());
  });

  testWidgets('parties jouées : calendrier et jours actifs', (tester) async {
    await _pump(tester, [_game('win', 1), _game('loss', 2), _game('win', 3), _game('win', 10)]);
    final slide = tester
        .widget<StorySlides>(find.byType(StorySlides))
        .slides
        .firstWhere((s) => s.label == 'Parties jouées');
    expect(slide.valueExtra, isA<ActivityCalendar>());
    final tiles = (slide.highlight! as StatTiles).tiles;
    expect(tiles.map((t) => (t.value, t.label)), [('4/30', 'jours actifs'), ('3', "jours d'affilée")]);
  });

  testWidgets('heure préférée : cadran et tuiles', (tester) async {
    await _pump(tester, [for (var i = 1; i <= 6; i++) _game('win', i)]);
    final slide = tester
        .widget<StorySlides>(find.byType(StorySlides))
        .slides
        .firstWhere((s) => s.label == 'Ton heure préférée pour jouer');
    expect(slide.valueExtra, isA<HourDial>());
    final tiles = (slide.highlight! as StatTiles).tiles;
    expect(tiles.first.label, startsWith('meilleure heure'));
    expect(tiles.first.accent, isNotNull);
    // 6 parties, une par jour : pas de journée record, le jour préféré
    // complète.
    expect(tiles, hasLength(2));
    expect(tiles.last.label, 'ton jour préféré');
  });
}
