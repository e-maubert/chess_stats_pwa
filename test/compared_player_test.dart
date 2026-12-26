import 'dart:async';

import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/chess_api_service.dart';
import 'package:chess_stats_pwa/services/chess_engine.dart';
import 'package:chess_stats_pwa/services/eval_store.dart';
import 'package:chess_stats_pwa/services/game_repository.dart';
import 'package:chess_stats_pwa/services/game_store.dart';
import 'package:chess_stats_pwa/services/monthly_games_source.dart';
import 'package:chess_stats_pwa/services/player_avatar_service.dart';
import 'package:chess_stats_pwa/viewmodels/blunder_stats_viewmodel.dart';
import 'package:chess_stats_pwa/viewmodels/color_stats_viewmodel.dart';
import 'package:chess_stats_pwa/viewmodels/compared_player_viewmodel.dart';
import 'package:chess_stats_pwa/viewmodels/move_quality_viewmodel.dart';
import 'package:chess_stats_pwa/viewmodels/player_games_viewmodel.dart';
import 'package:chess_stats_pwa/models/opening_family.dart';
import 'package:chess_stats_pwa/viewmodels/stats_filter_viewmodel.dart';
import 'package:chess_stats_pwa/viewmodels/stats_period_viewmodel.dart';
import 'package:chess_stats_pwa/widgets/color_stats_card.dart';
import 'package:chess_stats_pwa/widgets/result_bar.dart';
import 'package:chess_stats_pwa/widgets/result_summary.dart';
import 'package:chess_stats_pwa/widgets/stats_filter_selectors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sembast/sembast_memory.dart';

final _now = DateTime.utc(2026, 11, 30, 12);
const _moves = '1. e4 {[%clk 0:03:00]} 1... e5 {[%clk 0:03:00]} 2. Nf3 {[%clk 0:02:59]} 1-0';

CountryGame _game(String player, int day, {String timeClass = 'blitz', int? rating}) => CountryGame(
      opponent: 'x',
      timeClass: timeClass,
      result: 'win',
      playerColor: 'white',
      opening: 'Kings-Pawn',
      rating: rating,
      endTime: DateTime.utc(2026, 11, day, 12),
      url: 'https://chess.com/game/$player$day$timeClass',
      moves: _moves,
    );

final _players = {
  'alice': [for (var day = 1; day <= 4; day++) _game('alice', day, rating: 1500)],
  'bob': [
    for (var day = 1; day <= 3; day++) _game('bob', day, rating: 1600 + day),
    _game('bob', 4, timeClass: 'rapid', rating: 2000),
  ],
  'idle': <CountryGame>[],
};

/// Source factice ; [gate] retient les réponses tant qu'il n'est pas fini.
class _Source implements MonthlyGamesSource {
  Future<void>? gate;

  @override
  Future<Map<YearMonth, List<CountryGame>>> fetchMonths(String username, List<YearMonth> months) async {
    await gate;
    if (username == 'offline') throw StateError('réseau');
    final games = _players[username.toLowerCase()];
    if (games == null) throw PlayerNotFoundException(username);
    return {
      for (final month in months)
        month: [
          for (final game in games)
            if (YearMonth.of(game.endTime!) == month) game
        ],
    };
  }
}

/// Moteur factice : toujours égal.
class _Channel implements UciChannel {
  final _controller = StreamController<String>.broadcast();

  @override
  Stream<String> get lines => _controller.stream;

  @override
  void send(String command) {
    final answer = switch (command) {
      'uci' => ['uciok'],
      'isready' => ['readyok'],
      final go when go.startsWith('go') => ['info depth 5 multipv 1 score cp 0 pv a2a3', 'bestmove a2a3'],
      _ => const <String>[],
    };
    scheduleMicrotask(() => answer.forEach(_controller.add));
  }

  @override
  void close() {}
}

Future<void> _until(bool Function() done) async {
  for (var i = 0; i < 400 && !done(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  expect(done(), isTrue);
}

void main() {
  late _Source source;
  late GameRepository repository;
  late EvalStore store;

  setUp(() {
    source = _Source();
    repository = GameRepository(store: GameStore(newDatabaseFactoryMemory()), source: source, now: () => _now);
    store = EvalStore(newDatabaseFactoryMemory());
  });

  /// Profil chess.com sans photo (aucune image à charger dans les tests).
  ComparisonViewModel comparison() => ComparisonViewModel(
        repository: repository,
        profiles: PlayerAvatarService(
            client: MockClient((request) async => request.url.path.endsWith('/bob')
                ? http.Response('{"name": "Bob Martin"}', 200)
                : http.Response('{}', 404))),
        username: 'Alice',
      );

  group('recherche', () {
    test('joueur trouvé : référence seulement si « Un autre joueur » est choisi', () async {
      final viewModel = comparison()..select(ComparisonTarget.player);
      expect(viewModel.player, isNull);
      final search = viewModel.searchPlayer(' Bob ');
      expect(viewModel.searching, isTrue);
      await search;
      expect(viewModel.searching, isFalse);
      expect(viewModel.player!.username, 'Bob');
      expect(viewModel.player!.games.length, 4);
      expect(viewModel.player!.rating('blitz', _now), 1602);
      expect(viewModel.player!.rating('bullet', _now), isNull);
      // Pas ajouté aux joueurs consultés.
      expect(await repository.viewedPlayers(), isEmpty);

      viewModel.select(ComparisonTarget.opponents);
      expect(viewModel.player, isNull);
      viewModel.select(ComparisonTarget.player);
      expect(viewModel.player!.username, 'Bob');
      viewModel.reset();
      viewModel.select(ComparisonTarget.player);
      expect(viewModel.player, isNull);
      expect(viewModel.query, isEmpty);
    });

    test('photo et nom : ceux du joueur choisi, oubliés avec lui', () async {
      final viewModel = comparison()..select(ComparisonTarget.player);
      await viewModel.searchPlayer('bob');
      expect(viewModel.playerProfile!.name, 'Bob Martin');
      viewModel.clearPlayer();
      expect(viewModel.playerProfile, isNull);
      expect(viewModel.player, isNull);
    });

    test('échecs distingués', () async {
      final viewModel = comparison()..select(ComparisonTarget.player);
      for (final (name, error) in [
        ('inconnu', ComparedPlayerError.notFound),
        ('a/b', ComparedPlayerError.notFound),
        ('idle', ComparedPlayerError.noGames),
        ('ALICE', ComparedPlayerError.samePlayer),
        ('offline', ComparedPlayerError.unavailable),
      ]) {
        await viewModel.searchPlayer(name);
        expect(viewModel.error, error, reason: name);
        expect(viewModel.player, isNull);
      }
    });

    test('remise à zéro pendant la recherche : résultat ignoré', () async {
      final gate = Completer<void>();
      source.gate = gate.future;
      final viewModel = comparison()..select(ComparisonTarget.player);
      final search = viewModel.searchPlayer('bob');
      viewModel.reset();
      gate.complete();
      await search;
      viewModel.select(ComparisonTarget.player);
      expect(viewModel.player, isNull);
      expect(viewModel.searching, isFalse);
    });

    test('404 de chess.com : joueur introuvable, autre erreur : non', () async {
      Future<void> fetch(int status) => ChessApiService(client: MockClient((_) async => http.Response('{}', status)))
          .fetchMonths('zz', [YearMonth.of(_now)]);
      await expectLater(fetch(404), throwsA(isA<PlayerNotFoundException>()));
      await expectLater(fetch(500), throwsA(isNot(isA<PlayerNotFoundException>())));
    });
  });

  group('analyses', () {
    MoveQualityViewModel quality(String player) => MoveQualityViewModel(
          _players[player]!,
          username: player,
          repository: repository,
          store: store,
          engineFactory: () => ChessEngine(open: _Channel.new),
          timeClassFilter: TimeClassViewModel()..select('blitz'),
        );

    test('qualité des coups : après le joueur affiché, jamais en même temps', () async {
      final main = quality('alice');
      final compared = ComparedMoveQualityViewModel(main, quality('bob'));
      expect(compared.analysis.active, isFalse);
      var together = false;
      compared.addListener(() => together |= main.running && compared.analysis.running);
      main.start();
      expect(main.running, isTrue);
      expect(compared.analysis.running, isFalse);
      await _until(() => compared.analysis.complete && !compared.analysis.running);
      expect(together, isFalse);
      expect(main.analysedGames, 4);
      // Ses 3 parties de blitz, pas celle de rapide.
      expect(compared.analysis.analysedGames, 3);
      expect(compared.analysis.counts.total, 6);
      compared.dispose();
      main.dispose();
    });

    test('profil : après le joueur affiché, dans la même cadence', () async {
      BlunderStatsViewModel profile(String player) => BlunderStatsViewModel(
            _players[player]!,
            now: _now,
            username: player,
            repository: repository,
            timeClassFilter: 'blitz',
            store: store,
            engineFactory: () => ChessEngine(open: _Channel.new),
            references: player == 'alice',
          );
      final main = profile('alice');
      final compared = ComparedProfileViewModel(main, profile('bob'));
      expect(compared.analysis.running, isFalse);
      unawaited(main.start());
      expect(compared.analysis.running, isFalse);
      await _until(() => compared.analysis.complete && !compared.analysis.running);
      expect(main.complete, isTrue);
      expect(compared.analysis.profile.games, 3);
      expect(compared.analysis.levelRating, 1602);
      compared.dispose();
      main.dispose();
    });
  });

  group('statistiques de victoire', () {
    CountryGame game(String color, String result, {String timeClass = 'blitz', String opening = 'Kings-Pawn'}) =>
        CountryGame(
          opponent: 'x',
          timeClass: timeClass,
          result: result,
          playerColor: color,
          opening: opening,
          endTime: _now,
        );
    List<(String?, int, int, int)> values(List<WinStatsRow> rows) =>
        [for (final row in rows) (row.color, row.stats.wins, row.stats.draws, row.stats.losses)];

    test('joueur choisi : mêmes jauges et mêmes filtres', () {
      final timeClass = TimeClassViewModel(), color = PlayerColorViewModel(), opening = OpeningFilterViewModel();
      final viewModel = ColorStatsViewModel(
        [game('white', 'win')],
        timeClassFilter: timeClass,
        colorFilter: color,
        openingFilter: opening,
      );
      final others = [
        game('white', 'win'),
        game('white', 'loss', timeClass: 'rapid'),
        game('black', 'draw'),
        game('black', 'win', opening: 'Queens-Gambit'),
      ];
      expect(values(viewModel.rowsOf(others)), [(null, 2, 1, 1), ('white', 1, 0, 1), ('black', 1, 1, 0)]);
      timeClass.select('blitz');
      expect(values(viewModel.rowsOf(others)), [(null, 2, 1, 0), ('white', 1, 0, 0), ('black', 1, 1, 0)]);
      color.select(PlayerColorViewModel.black);
      expect(values(viewModel.rowsOf(others)), [('black', 1, 1, 0)]);
      expect(viewModel.rowsOf(others).length, viewModel.rows.length);
      opening.select(OpeningFamily.getFamilyName('Queens-Gambit'));
      expect(values(viewModel.rowsOf(others)), [('black', 1, 0, 0)]);
      expect(viewModel.rowsOf(const []).single.stats.totalGames, 0);
    });
  });

  testWidgets('statistiques de victoire : jauges du joueur choisi, puis sans lui', (tester) async {
    final viewModel = comparison()..select(ComparisonTarget.player);
    final timeClass = TimeClassViewModel();
    final shown = (await tester.runAsync(() async {
      await viewModel.searchPlayer('bob');
      return PlayerGamesViewModel(repository, 'alice', initialGames: _players['alice'], upToDate: true);
    }))!;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiProvider(
        providers: [
          Provider.value(value: repository),
          ChangeNotifierProvider.value(value: viewModel),
          ChangeNotifierProvider.value(value: shown),
          ChangeNotifierProvider.value(value: timeClass),
          ChangeNotifierProvider(create: (_) => PlayerColorViewModel()),
          ChangeNotifierProvider(create: (_) => OpeningFilterViewModel()),
          ChangeNotifierProvider(create: (_) => StatsPeriodViewModel()),
          ChangeNotifierProvider(create: (_) => RatedFilterViewModel()),
        ],
        child: Scaffold(
          body: SingleChildScrollView(child: SizedBox(width: 340, child: ColorStatsCard(games: _players['alice']!))),
        ),
      ),
    ));
    // Une seule jauge par ligne, avec les deux barres (aucun des deux n'a
    // joué avec les noirs) : le joueur affiché d'abord, l'autre estompé.
    expect(find.byType(ResultSummary), findsNWidgets(3));
    expect(find.byType(ResultBar), findsNWidgets(4));
    final bars = tester.widgetList<ResultBar>(find.byType(ResultBar)).toList();
    expect([bars[0].wins, bars[1].wins], [4, 4]);
    expect(bars[0].opacity, 1);
    expect(bars[1].opacity, lessThan(1));
    expect(find.text('Toi : V 100% (4) · N 0% (0) · D 0% (0)'), findsNWidgets(2));
    expect(find.text('bob : V 100% (4) · N 0% (0) · D 0% (0)'), findsNWidgets(2));
    expect(find.text('bob : Parties jouées: 0'), findsOneWidget);
    // Toutes cadences : classements mêlés, pas affichés.
    expect(find.textContaining('Classement en'), findsNothing);
    timeClass.select('blitz');
    await tester.pumpAndSettle();
    expect(find.textContaining('Classement en blitz : 1602 pour bob, 1500 pour toi'), findsOneWidget);
    viewModel.select(ComparisonTarget.opponents);
    await tester.pumpAndSettle();
    expect(find.byType(ResultBar), findsNWidgets(2));
    expect(find.textContaining('bob'), findsNothing);
    expect(find.textContaining('Toi'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu : le champ apparaît, cherche le joueur et montre les erreurs', (tester) async {
    final viewModel = comparison();
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('fr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: ChangeNotifierProvider.value(
        value: viewModel,
        child: const Scaffold(body: SizedBox(width: 260, child: ComparisonSelector())),
      ),
    ));
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Un autre joueur'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'alice');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.textContaining('déjà affiché'), findsOneWidget);
    await tester.runAsync(() => viewModel.searchPlayer('bob'));
    await tester.pumpAndSettle();
    // Trouvé : sa carte remplace le champ.
    expect(find.byType(TextField), findsNothing);
    expect(find.text('bob'), findsOneWidget);
    expect(find.text('Bob Martin'), findsOneWidget);
    expect(find.text('4 parties récentes'), findsOneWidget);
    // Changer de joueur : champ vide, prêt à la saisie.
    await tester.tap(find.byTooltip('Changer de joueur'));
    await tester.pumpAndSettle();
    expect(viewModel.player, isNull);
    expect(viewModel.target, ComparisonTarget.player);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
    expect(field.focusNode!.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });
}
