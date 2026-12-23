import 'dart:convert';

import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/services/chess_api_service.dart';
import 'package:chess_stats_pwa/services/draw_stats_service.dart';
import 'package:chess_stats_pwa/services/eval_store.dart';
import 'package:chess_stats_pwa/viewmodels/stats_filter_viewmodel.dart';
import 'package:chess_stats_pwa/widgets/draw_stats_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

CountryGame g(String result, [DrawCause? drawCause, String timeClass = 'blitz']) => CountryGame(
      opponent: 'bob',
      timeClass: timeClass,
      result: result,
      playerColor: 'white',
      opening: 'Sicilian Defense',
      drawCause: drawCause,
    );

void main() {
  test('raison lue dans le résultat chess.com, seulement pour les nulles', () async {
    const codes = ['repetition', 'agreed', 'stalemate', 'insufficient', '50move', 'nouveau', 'win'];
    final client = MockClient((request) async => http.Response(
          jsonEncode({
            'games': [
              for (final code in codes)
                {
                  'time_class': 'blitz',
                  'time_control': '180',
                  'white': {'username': 'Alice', 'result': code},
                  'black': {'username': 'Bob', 'result': code == 'win' ? 'resigned' : code},
                },
            ],
          }),
          200,
        ));
    const month = YearMonth(2026, 11);
    final games = (await ChessApiService(client: client).fetchMonths('alice', [month]))[month]!;
    expect(games.map((game) => game.drawCause), [
      DrawCause.repetition,
      DrawCause.agreement,
      DrawCause.stalemate,
      DrawCause.insufficientMaterial,
      DrawCause.fiftyMoves,
      DrawCause.other,
      null,
    ]);
  });

  test('temps écoulé : le joueur au trait est celui qui est tombé au temps', () {
    // Parties réelles : tour contre roi seul, trait aux blancs ; roi seul
    // contre dame, trait aux noirs.
    const whiteToMove = '8/5R2/2k5/8/6P1/6K1/8/8 w - - 5 103';
    const blackToMove = '8/8/8/8/8/5k1K/6q1/8 b - - 5 109';
    DrawCause cause(String? fen, bool isWhite) =>
        DrawStatsService.drawCause('timevsinsufficient', fen: fen, isWhite: isWhite);

    expect(cause(whiteToMove, true), DrawCause.playerOutOfTime);
    expect(cause(whiteToMove, false), DrawCause.opponentOutOfTime);
    expect(cause(blackToMove, true), DrawCause.opponentOutOfTime);
    expect(cause(blackToMove, false), DrawCause.playerOutOfTime);
    expect(cause(null, true), DrawCause.other);
  });

  test('partie annulée (« aborted ») écartée : ce n\'est pas une nulle', () async {
    final client = MockClient((request) async => http.Response(
          jsonEncode({
            'games': [
              for (final code in ['aborted', 'agreed'])
                {
                  'time_class': 'bullet',
                  'white': {'username': 'Alice', 'result': code},
                  'black': {'username': 'Bob', 'result': code},
                },
            ],
          }),
          200,
        ));
    const month = YearMonth(2026, 11);
    final games = (await ChessApiService(client: client).fetchMonths('alice', [month]))[month]!;
    expect(games.map((game) => game.drawCause), [DrawCause.agreement]);
  });

  test('drawCause survit au stockage (toJson / fromJson)', () {
    expect(CountryGame.fromJson(g('draw', DrawCause.stalemate).toJson()).drawCause, DrawCause.stalemate);
    expect(CountryGame.fromJson(g('win').toJson()).drawCause, isNull);
  });

  final games = [
    g('draw', DrawCause.stalemate),
    g('draw', DrawCause.repetition),
    g('draw', DrawCause.repetition),
    g('draw', DrawCause.agreement, 'bullet'),
    g('win'),
    g('loss'),
  ];

  test('regroupement par raison, de la plus fréquente à la moins fréquente', () {
    final all = DrawStatsService.aggregate(games);
    expect((all.draws, all.games), (4, 6));
    expect(all.causes, [
      (cause: DrawCause.repetition, count: 2),
      (cause: DrawCause.agreement, count: 1),
      (cause: DrawCause.stalemate, count: 1),
    ]);

    final bullet = DrawStatsService.aggregate(games, timeClass: 'bullet');
    expect((bullet.draws, bullet.games), (1, 1));
    expect(bullet.causes.single.cause, DrawCause.agreement);
    expect(DrawStatsService.aggregate([g('win')]).causes, isEmpty);
  });

  testWidgets('carte : raisons affichées, et message si les filtres ne laissent aucune nulle', (tester) async {
    Future<void> show(List<CountryGame> games) => tester.pumpWidget(MultiProvider(
          providers: [
            Provider<EvalStore?>.value(value: null),
            ChangeNotifierProvider(create: (_) => TimeClassViewModel()),
            ChangeNotifierProvider(create: (_) => PlayerColorViewModel()),
            ChangeNotifierProvider(create: (_) => OpeningFilterViewModel()),
          ],
          child: MaterialApp(
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: DrawStatsCard(games: games)),
          ),
        ));

    await show(games);
    // Espaces insécables du format français devant « % ».
    expect(find.textContaining(RegExp(r'^4 parties nulles sur 6 \(66,7\s%\)$')), findsOneWidget);
    expect(find.text('2 (50%)'), findsOneWidget);
    expect(find.text('1 (25%)'), findsNWidgets(2));
    expect(find.text('Répétition de coups'), findsOneWidget);
    expect(find.text('Pat'), findsOneWidget);
    expect(find.text('Règle des 50 coups'), findsNothing);

    expect(find.text('Raisons'), findsOneWidget);
    expect(find.text('Bilan'), findsOneWidget);

    // Nulles au temps : jugées sans moteur (indisponible dans les tests).
    await show([g('draw', DrawCause.playerOutOfTime), g('draw', DrawCause.opponentOutOfTime)]);
    expect(find.text('Victoires manquées'), findsOneWidget);
    expect(find.text('Défaites évitées'), findsOneWidget);
    // Une fois par raison, une fois au bilan.
    expect(find.text('1 (50%)'), findsNWidgets(4));

    await show([g('win')]);
    expect(find.text('Aucune partie nulle avec ces filtres'), findsOneWidget);
  });
}
