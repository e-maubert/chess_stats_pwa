import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:chess_stats_pwa/models/blunder.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/models/move_quality.dart';
import 'package:chess_stats_pwa/models/year_month.dart';
import 'package:chess_stats_pwa/screens/scouting_screen.dart';
import 'package:chess_stats_pwa/services/game_analysis_runner.dart';
import 'package:chess_stats_pwa/services/game_repository.dart';
import 'package:chess_stats_pwa/services/game_store.dart';
import 'package:chess_stats_pwa/services/monthly_games_source.dart';
import 'package:chess_stats_pwa/services/scouting_service.dart';
import 'package:chess_stats_pwa/theme/app_theme.dart';
import 'package:chess_stats_pwa/widgets/form_piece.dart';
import 'package:chess_stats_pwa/widgets/opening_line_board.dart';
import 'package:chess_stats_pwa/widgets/player_avatar.dart';
import 'package:chess_stats_pwa/widgets/result_badges.dart';
import 'package:chess_stats_pwa/widgets/result_bar.dart';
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

final _now = DateTime.utc(2026, 11, 23, 12);

/// Analyse factice : chaque partie a une gaffe (fourchette), 1.f3 punie
/// par 1…e5.
class _FakeRunner extends GameAnalysisRunner {
  /// Vrai : une partie sur deux, la gaffe laisse une pièce en prise au lieu
  /// d'une fourchette (deux types de gaffe qui reviennent).
  final bool mixed;

  _FakeRunner(GameRepository repository, {this.mixed = false}) : super(username: 'hikaru', repository: repository);

  @override
  Future<void> run(
    List<CountryGame> games, {
    required bool Function() cancelled,
    bool Function(GameMoveAnalysis analysis)? usable,
    required void Function(CountryGame game, GameMoveAnalysis? analysis) onResult,
    void Function(int index)? onStart,
    void Function(double progress)? onProgress,
  }) async {
    for (final (index, game) in games.indexed) {
      onResult(
        game,
        GameMoveAnalysis(MoveQualityCounts.empty, [
          Blunder(
            fen: 'rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1',
            ply: 0,
            uci: 'f2f3',
            replyUci: 'e7e5',
            cost: BlunderCost.other,
            motif: mixed && index.isOdd ? BlunderMotif.hangingPiece : BlunderMotif.fork,
            phase: GamePhase.opening,
          ),
        ]),
      );
    }
  }
}

List<CountryGame> _games(int count,
        {required String result,
        String color = 'white',
        String opening = 'Italian-Game',
        String timeClass = 'blitz',
        List<String>? moves}) =>
    [
      for (var i = 0; i < count; i++)
        CountryGame(
          opponent: 'x$i',
          timeClass: timeClass,
          result: result,
          playerColor: color,
          opening: opening,
          rating: 1500,
          openingMoves: moves,
          endTime: _now.subtract(Duration(hours: i + 1)),
        ),
    ];

Future<void> _pump(WidgetTester tester, List<CountryGame> games, {bool blunders = false, bool mixed = false}) async {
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
      home: ScoutingScreen(
        username: 'hikaru',
        games: games,
        upToDate: true,
        // Pas d'appel réseau : profil sans photo, l'initiale s'affiche.
        loadProfile: (_) async => null,
        analysisRunner:
            blunders ? (context) => _FakeRunner(context.read<GameRepository>(), mixed: mixed) : (_) => null,
      ),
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

  testWidgets('cadence, forme, ouvertures par couleur puis plan de jeu', (tester) async {
    await _pump(tester, [
      ..._games(12, result: 'win', moves: ['d4', 'd5']),
      ..._games(8, result: 'loss', opening: 'Queens-Pawn-Opening', moves: ['d4', 'e6']),
      ..._games(3, result: 'win', color: 'black', opening: 'French-Defense', moves: ['e4', 'e6']),
      ..._games(3, result: 'loss', color: 'black', opening: 'French-Defense', moves: ['e4', 'e6']),
    ]);

    // 1. Cadence analysée, dès la présentation.
    expect(find.text('Comment battre hikaru'), findsOneWidget);
    expect(find.text('en blitz'), findsOneWidget);
    expect(find.textContaining('26 parties de Blitz'), findsOneWidget);
    expect(find.text('Aucune autre cadence jouée sur la période.'), findsOneWidget);

    await _next(tester);
    expect(find.text('Sa forme du moment'), findsOneWidget);
    expect(find.byType(FormPiece), findsOneWidget);
    expect(find.byType(ResultBadges), findsOneWidget);
    expect(find.text('Sur ses 20 dernières parties'), findsOneWidget);

    await _next(tester);
    expect(find.text("Ses ouvertures les plus jouées en blanc"), findsOneWidget);
    // Carrousel : la plus jouée d'abord, avec son échiquier et son conseil.
    expect(find.byType(ResultBar), findsOneWidget);
    expect(find.byType(OpeningLineBoard), findsOneWidget);
    expect(find.textContaining('12 parties · 100'), findsOneWidget);
    expect(find.textContaining('Évite 1.d4 d5 : 100'), findsOneWidget);
    // Un appui dans le carrousel ne change pas de diapo ; la flèche change
    // d'ouverture.
    await tester.tap(find.textContaining('Évite 1.d4 d5 : 100'));
    await tester.pumpAndSettle();
    expect(find.text("Ses ouvertures les plus jouées en blanc"), findsOneWidget);
    await tester.ensureVisible(find.byTooltip('Ouverture suivante'));
    await tester.tap(find.byTooltip('Ouverture suivante'));
    await tester.pumpAndSettle();
    expect(find.text("Ses ouvertures les plus jouées en blanc"), findsOneWidget);
    expect(find.textContaining('8 parties · 0'), findsOneWidget);
    expect(find.textContaining("Vise 1.d4 e6 : seulement 0"), findsOneWidget);
    // Le conseil général passe sur la diapo suivante.
    expect(find.textContaining('Contre 1.d4'), findsNothing);

    // Ton plan contre ses blancs : son premier coup, la suite conseillée
    // sur l'échiquier et le conseil.
    await _next(tester);
    expect(find.text('Ton plan contre ses blancs'), findsOneWidget);
    expect(find.byType(OpeningLineBoard), findsOneWidget);
    expect(find.text('1.d4 e6'), findsOneWidget);
    expect(find.textContaining('Premier coup : 1.d4 (Partie du pion dame) dans 100'), findsOneWidget);
    expect(find.textContaining('Contre 1.d4, réponds 1…e6 (Défense Horwitz) :'), findsOneWidget);

    // Avec les noirs, aucun premier coup ne ressort : pas de diapo « Ton
    // plan ».
    await _next(tester);
    expect(find.text("Ses ouvertures les plus jouées en noir"), findsOneWidget);
    expect(find.textContaining('Aucun premier coup ne ressort'), findsNothing);

    // Habitudes : seules les diapos avec une conclusion s'affichent. Phases
    // inconnues (parties de test sans coups) : ni phase ni gestion du temps.
    final habits = <String>[];
    for (var i = 0; i < 6 && find.text('Ton plan de jeu').evaluate().isEmpty; i++) {
      await _next(tester);
      expect(find.text('Pas assez de parties pour conclure'), findsNothing);
      expect(find.text('Ton plan contre ses noirs'), findsNothing);
      for (final label in ['Où ton adversaire craque', 'Sa gestion du temps', 'Après une défaite', "Selon l'heure"]) {
        if (find.text(label).evaluate().isNotEmpty) habits.add(label);
      }
    }
    expect(habits, isNot(contains('Où ton adversaire craque')));
    expect(habits, isNot(contains('Sa gestion du temps')));
    expect(find.text('Ton plan de jeu'), findsOneWidget);
    expect(find.text("Quand l'adversaire joue les blancs"), findsOneWidget);
    expect(find.textContaining('Contre 1.d4, réponds 1…e6'), findsOneWidget);
    expect(find.text('Voir ses statistiques'), findsOneWidget);

    // Un appui sur un conseil ramène à la diapo qui le détaille.
    await tester.tap(find.textContaining('Contre 1.d4, réponds 1…e6'));
    await tester.pumpAndSettle();
    expect(find.text('Ton plan contre ses blancs'), findsOneWidget);
    expect(find.text('Ton plan de jeu'), findsNothing);
  });

  testWidgets('présentation : photo du joueur et roulette sur la cadence', (tester) async {
    await _pump(tester, _games(12, result: 'win'));
    expect(find.byType(PlayerAvatar), findsOneWidget);
    expect(find.text('H'), findsOneWidget);
    expect(find.byType(TimeClassRoulette), findsOneWidget);
    expect(find.text('en blitz'), findsOneWidget);
  });

  testWidgets('changement de cadence : roulette à nouveau, sans bouton en double', (tester) async {
    await _pump(tester, [
      ..._games(25, result: 'win'),
      ..._games(12, result: 'loss', timeClass: 'bullet'),
    ]);
    // Le sélecteur de cadence suffit : plus de bouton « Analyser le bullet ».
    expect(find.textContaining('Analyser'), findsNothing);

    await tester.ensureVisible(find.text('Bullet').last);
    await tester.tap(find.text('Bullet').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(TimeClassRoulette), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('en bullet'), findsWidgets);
    expect(find.textContaining('parties de Bullet'), findsOneWidget);
  });

  testWidgets('forme du moment : les pièces défilent puis s\'arrêtent sur la bonne', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Center(child: FormPieceRoulette(level: FormLevel.good))));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(FormPiece), findsNothing);
    await tester.pumpAndSettle();
    expect(tester.widget<FormPiece>(find.byType(FormPiece)).level, FormLevel.good);
  });

  for (final (result, color) in [('win', AppTheme.winBadge), ('checkmated', AppTheme.lossBadge)]) {
    testWidgets('forme du moment : part de victoires en pastille ($result)', (tester) async {
      await _pump(tester, _games(25, result: result));
      await _next(tester);
      final badge = tester.widget<ResultBadge>(
          find.ancestor(of: find.textContaining('de victoires'), matching: find.byType(ResultBadge)));
      expect(badge.color, color);
    });
  }

  testWidgets('ses gaffes : type le plus fréquent, exemple et conseil, après les ouvertures', (tester) async {
    await _pump(tester, _games(12, result: 'win'), blunders: true);
    await _next(tester);
    await _next(tester);
    expect(find.text("Ses ouvertures les plus jouées en blanc"), findsOneWidget);
    await _next(tester);
    expect(find.text('Ses gaffes les plus fréquentes'), findsOneWidget);
    expect(find.text('Fourchettes'), findsOneWidget);
    expect(find.text('12 de ses 12 gaffes sur ses 12 dernières parties'), findsOneWidget);
    expect(find.text('Sa gaffe : 1.f3'), findsOneWidget);
    expect(find.textContaining('La punition : 1'), findsOneWidget);
    expect(find.textContaining('Cherche les fourchettes'), findsOneWidget);
  });

  testWidgets('ses gaffes : plusieurs types qui reviennent, une page chacun', (tester) async {
    await _pump(tester, _games(12, result: 'win'), blunders: true, mixed: true);
    await _next(tester);
    await _next(tester);
    await _next(tester);
    expect(find.text('Ses gaffes les plus fréquentes'), findsOneWidget);
    expect(find.text('12 gaffes sur ses 12 dernières parties'), findsOneWidget);
    // À égalité (6 et 6), les pièces en prise d'abord.
    expect(find.text('1. Pièces en prise'), findsOneWidget);
    expect(find.text('6 de ses 12 gaffes'), findsOneWidget);
    expect(find.textContaining('ses pièces restent souvent en prise'), findsOneWidget);

    await tester.ensureVisible(find.byTooltip('Type de gaffe suivant'));
    await tester.tap(find.byTooltip('Type de gaffe suivant'));
    await tester.pumpAndSettle();
    expect(find.text('2. Fourchettes'), findsOneWidget);
    expect(find.textContaining('Cherche les fourchettes'), findsOneWidget);
    // Toujours sur la diapo des gaffes.
    expect(find.text('Ses gaffes les plus fréquentes'), findsOneWidget);
  });

  testWidgets('sans partie : message et accès aux stats', (tester) async {
    await _pump(tester, const []);
    expect(find.text('Pas assez de parties pour analyser ce joueur'), findsOneWidget);
    expect(find.text('Voir ses statistiques'), findsOneWidget);
  });
}
