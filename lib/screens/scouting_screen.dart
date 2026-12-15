import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:chess_stats_pwa/l10n/app_localizations.dart';

import '../models/country_game.dart';
import '../models/game_phase_summary.dart';
import '../services/blunder_service.dart';
import '../services/blunder_stats_service.dart';
import '../services/eval_store.dart';
import '../services/game_analysis_runner.dart';
import '../services/position_evaluator.dart';
import '../services/shared_eval_store.dart';
import '../services/game_repository.dart';
import '../services/opening_improvement_service.dart';
import '../services/opening_move_names.dart';
import '../services/opening_name_service.dart';
import '../services/player_avatar_service.dart';
import '../services/player_link_service.dart';
import '../services/scouting_service.dart';
import '../theme/app_theme.dart';
import '../viewmodels/scouting_viewmodel.dart';
import '../widgets/chess_board_view.dart';
import '../widgets/form_piece.dart';
import '../widgets/player_app_bar_title.dart';
import '../widgets/player_avatar.dart';
import '../widgets/result_badges.dart';
import '../widgets/result_bar.dart';
import '../widgets/opening_line_board.dart';
import '../widgets/option_toggle.dart';
import '../widgets/page_carousel.dart';
import '../widgets/share_player.dart';
import '../widgets/stats_filter_selectors.dart';
import '../widgets/story_slides.dart';
import '../widgets/theme_toggle_button.dart';
import '../widgets/time_class_roulette.dart';
import 'player_route.dart';
import 'stats_screen.dart';

/// « Comment battre ce joueur », en diapositives : cadence analysée (et la
/// moins réussie), forme du moment, ouvertures avec les blancs puis les
/// noirs (conseils sur les seuls coups que choisit l'adversaire), et un
/// plan de jeu. Chaque diapositive donne un conseil, pas seulement un
/// chiffre.
class ScoutingScreen extends StatelessWidget {
  final String username;
  final List<CountryGame> games;

  /// [games] viennent d'être téléchargées : pas de mise à jour.
  final bool upToDate;

  /// Ouvert depuis la page des stats : en sortir y ramène.
  final bool fromStats;

  /// Cadence choisie ; null = la plus jouée.
  final String? timeClass;

  /// Lecture du profil chess.com (photo) ; par défaut, l'API publique.
  final Future<PublicProfile?> Function(String username)? loadProfile;

  /// Analyse au moteur de ses parties (diapo des gaffes) ; par défaut,
  /// celle de l'application (stockage local, base partagée). null : pas
  /// d'analyse (tests).
  final GameAnalysisRunner? Function(BuildContext context)? analysisRunner;

  static final PlayerAvatarService _avatars = PlayerAvatarService();

  const ScoutingScreen({
    super.key,
    required this.username,
    required this.games,
    this.upToDate = false,
    this.fromStats = false,
    this.timeClass,
    this.loadProfile,
    this.analysisRunner,
  });

  /// Analyse de l'application, null si ses services ne sont pas fournis.
  GameAnalysisRunner? _defaultRunner(BuildContext context) {
    try {
      return GameAnalysisRunner(
        username: username,
        repository: context.read<GameRepository>(),
        store: context.read<EvalStore>(),
        shared: context.read<SharedEvalStore?>(),
        book: context.read<PositionEvaluator>(),
      );
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ScoutingViewModel(
        context.read<GameRepository>(),
        username,
        games: games,
        upToDate: upToDate,
        timeClass: timeClass,
        loadProfile: loadProfile ?? _avatars.profile,
        analysisRunner: (analysisRunner ?? _defaultRunner)(context),
      ),
      child: Consumer<ScoutingViewModel>(
        builder: (context, viewModel, _) {
          final l10n = AppLocalizations.of(context)!;
          void openStats() => _openStats(context, viewModel);
          return Scaffold(
            appBar: AppBar(
              title: PlayerAppBarTitle(username: username),
              actions: [
                TextButton(onPressed: openStats, child: Text(l10n.recapSkip)),
                const ThemeToggleButton(),
              ],
            ),
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: StorySlides(
                  // Nouvelle série de diapositives quand le rapport change
                  // (parties mises à jour).
                  key: ObjectKey(viewModel.report),
                  slides: _slides(context, l10n, viewModel, openStats),
                  onFinished: openStats,
                  onPageChanged: viewModel.slideReached,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Page des stats du joueur : simple retour si l'on en vient, sinon elle
  /// remplace cette page (le retour ramène à la recherche).
  void _openStats(BuildContext context, ScoutingViewModel viewModel) {
    if (fromStats) {
      Navigator.pop(context);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        settings: RouteSettings(name: PlayerLinkService.path(username)),
        builder: (_) => StatsScreen(username: username, initialGames: viewModel.games, upToDate: viewModel.upToDate),
      ),
    );
  }

  /// Même page dans la cadence [value], à sa propre adresse.
  void _openTimeClass(BuildContext context, ScoutingViewModel viewModel, String value) {
    Navigator.pushReplacement(
      context,
      scoutRoute(
        username,
        viewModel.games,
        upToDate: viewModel.upToDate,
        fromStats: fromStats,
        timeClass: value,
      ),
    );
  }

  /// Diapo « Ses gaffes » : type de gaffe le plus fréquent (sinon, combien
  /// par partie), une de ses gaffes sur l'échiquier et le conseil. Plusieurs
  /// types qui reviennent : un carrousel, une page par type (du plus
  /// fréquent au moins fréquent) avec sa part des gaffes, un exemple et son
  /// conseil.
  StorySlide _blunderSlide(AppLocalizations l10n, BlunderInsight insight, String Function(double) percent) {
    final perGame = NumberFormat.decimalPatternDigits(locale: l10n.localeName, decimalDigits: 1).format(insight.perGame);
    String title(BlunderFocus focus) => switch (focus) {
          BlunderFocus.hangingPiece => l10n.scoutBlunderHangingPiece,
          BlunderFocus.fork => l10n.scoutBlunderFork,
          BlunderFocus.backRankMate => l10n.scoutBlunderBackRank,
          BlunderFocus.thrownWin => l10n.scoutBlunderThrownWin,
        };
    String tip(BlunderFocus focus) => _blunderTip(l10n, focus);
    final groups = insight.groups;
    if (groups.length > 1) {
      return StorySlide(
        label: l10n.scoutBlundersLabel,
        highlight: PageCarousel(
          previousTooltip: l10n.scoutBlunderPrevious,
          nextTooltip: l10n.scoutBlunderNext,
          pageLabel: l10n.scoutBlunderPage,
          pages: [
            for (final (index, group) in groups.indexed)
              _BlunderPage(
                title: '${index + 1}. ${title(group.focus)}',
                share: group.count / insight.blunders,
                shareText: l10n.scoutBlunderGroupCount(group.count, insight.blunders),
                example: group.example,
                tip: tip(group.focus),
              ),
          ],
        ),
        details: [l10n.scoutBlundersCount(insight.blunders, insight.games), l10n.scoutBlundersPerGame(perGame)],
      );
    }
    final focus = insight.focus;
    return StorySlide(
      label: l10n.scoutBlundersLabel,
      value: focus == null ? l10n.scoutBlundersPerGame(perGame) : title(focus),
      smallValue: focus == null,
      caption: focus == null
          ? l10n.scoutBlundersCount(insight.blunders, insight.games)
          : l10n.scoutBlundersFocusCount(insight.focusCount, insight.blunders, insight.games),
      highlight: _BlunderExample(example: insight.example),
      details: [if (focus != null) l10n.scoutBlundersPerGame(perGame)],
      tip: focus == null ? l10n.scoutBlunderTipNone : tip(focus),
    );
  }

  /// Conseil contre le type de gaffe [focus].
  static String _blunderTip(AppLocalizations l10n, BlunderFocus focus) => switch (focus) {
        BlunderFocus.hangingPiece => l10n.scoutBlunderTipHangingPiece,
        BlunderFocus.fork => l10n.scoutBlunderTipFork,
        BlunderFocus.backRankMate => l10n.scoutBlunderTipBackRank,
        BlunderFocus.thrownWin => l10n.scoutBlunderTipThrownWin,
      };

  List<StorySlide> _slides(
      BuildContext context, AppLocalizations l10n, ScoutingViewModel viewModel, VoidCallback openStats) {
    final report = viewModel.report;
    final percentFormat = NumberFormat.percentPattern(Localizations.localeOf(context).toString());
    String percent(double value) => percentFormat.format(value);
    String opening(String family) =>
        l10n.openingFamilyName(OpeningNameService.key(family), OpeningNameService.fallback(family));
    String timeClass(String value) => FilterLabels.timeClass(value, l10n);

    // Lignes « nom, barre des résultats, parties et taux de victoire ».
    Widget resultsList(List<(String, GameResults)> rows) => _ResultsList(
          rows: rows,
          results: (results) => l10n.scoutOpeningResults(results.games, percent(results.winRate)),
        );

    final seeStats = FilledButton.tonal(onPressed: openStats, child: Text(l10n.scoutSeeStats));

    // Choix de la cadence analysée (au moins deux cadences assez jouées).
    final choosable = viewModel.choosableTimeClasses;
    final analyzedTimeClass = report?.timeClass ?? this.timeClass;
    final Widget? timeClassChoice = choosable.length < 2
        ? null
        // Fond du thème sous le sélecteur : lisible sur la couleur vive
        // de la diapo, en clair comme en sombre (comme les boutons).
        : Material(
            color: Theme.of(context).colorScheme.surface,
            shape: const StadiumBorder(),
            child: OptionToggle<String>(
              options: choosable,
              selected: choosable.contains(analyzedTimeClass) ? analyzedTimeClass! : choosable.first,
              labelOf: timeClass,
              onChanged: (value) {
                if (value != analyzedTimeClass) _openTimeClass(context, viewModel, value);
              },
            ),
          );

    if (report == null) {
      return [
        StorySlide(
          label: l10n.scoutIntroLabel,
          value: l10n.scoutEmpty,
          action: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (timeClassChoice != null) ...[timeClassChoice, const SizedBox(height: 12)],
              seeStats,
            ],
          ),
        ),
      ];
    }

    final focus = timeClass(report.timeClass);
    final spinIndex = viewModel.spinsTimeClass ? ScoutingService.timeClasses.indexOf(report.timeClass) : -1;
    final form = report.form;
    final cadence = report.cadence;
    final weakest = timeClass(cadence.weakest);

    String formTip() => switch (form.level) {
          FormLevel.collapse => l10n.scoutFormTipCollapse,
          FormLevel.slump => l10n.scoutFormTipSlump,
          FormLevel.steady => l10n.scoutFormTipSteady,
          FormLevel.good => l10n.scoutFormTipGood,
          FormLevel.legendary => l10n.scoutFormTipLegendary,
        };

    // Notation des coups : « 1.d4 » pour les blancs, « 1…e6 » pour les noirs,
    // suivie du nom de l'ouverture quand il est connu (« 1…e6 (défense
    // Horwitz) »).
    String named(String move, String? family) => family == null ? move : l10n.scoutMoveWithName(move, opening(family));
    String whiteMove(String move) => named('1.$move', OpeningMoveNames.firstMove(move));
    String blackMove(String first, String move) => named('1…$move', OpeningMoveNames.reply(first, move));

    // Quand il a les blancs : réponse à son premier coup habituel.
    String? whiteTip() {
      final repertoire = report.white;
      final main = repertoire.mainMove;
      if (main == null) return null;
      final move = '1.${main.move}';
      final target = repertoire.target;
      final avoid = repertoire.avoid;
      if (target != null) {
        return l10n.scoutReplyTarget(
            move, blackMove(main.move, target.move), percent(target.results.winRate), target.games);
      }
      if (avoid != null) {
        return l10n.scoutReplyAvoid(
            move, blackMove(main.move, avoid.move), percent(avoid.results.winRate), avoid.games);
      }
      return l10n.scoutReplyNone(move);
    }

    // Quand il a les noirs : premier coup des blancs.
    String? blackTip() {
      final repertoire = report.black;
      final target = repertoire.target;
      final avoid = repertoire.avoid;
      if (target != null)
        return l10n.scoutFirstMoveTarget(whiteMove(target.move), percent(target.results.winRate), target.games);
      if (avoid != null)
        return l10n.scoutFirstMoveAvoid(whiteMove(avoid.move), percent(avoid.results.winRate), avoid.games);
      return repertoire.games > 0 ? l10n.scoutFirstMoveNone : null;
    }

    // Conseil d'une page du carrousel : coup à viser ou à éviter dans cette
    // ouverture, sinon un constat sur ses résultats.
    String openingAdvice(OpeningRecord record) {
      final advice = record.advice;
      if (advice != null) {
        final moves = OpeningImprovementService.formatLine(advice.moves, letters: l10n.sanPieceLetters);
        final rate = percent(advice.results.winRate);
        return advice.play
            ? l10n.scoutOpeningAdvicePlay(moves, rate, advice.results.games)
            : l10n.scoutOpeningAdviceAvoid(moves, rate, advice.results.games);
      }
      final winRate = record.results.winRate;
      return winRate >= 0.6
          ? l10n.scoutOpeningStrong
          : winRate < 0.4
              ? l10n.scoutOpeningWeak
              : l10n.scoutOpeningNothing;
    }

    // Ouvertures en carrousel, la plus jouée d'abord : échiquier qui la
    // rejoue (vu du côté de son adversaire), résultats et conseil.
    // Pion de sa couleur en tête (comme les ouvertures fétiches du bilan).
    StorySlide? repertoireSlide(ColorRepertoire repertoire, String label, {required bool flipped}) =>
        repertoire.top.isEmpty
        ? null
        : StorySlide(
            illustration: ColorPawn(
              white: flipped,
              size: 56,
              semanticLabel: flipped ? l10n.withWhite : l10n.withBlack,
            ),
            label: label,
            highlight: PageCarousel(
              previousTooltip: l10n.scoutOpeningPrevious,
              nextTooltip: l10n.scoutOpeningNext,
              pageLabel: l10n.scoutOpeningPage,
              pages: [
                for (final (index, record) in repertoire.top.indexed)
                  _OpeningPage(
                    title: '${index + 1}. ${opening(record.family)}',
                    line: record.line,
                    flipped: flipped,
                    results: record.results,
                    resultsText: l10n.scoutOpeningResults(record.results.games, percent(record.results.winRate)),
                    advice: openingAdvice(record),
                  ),
              ],
            ),
            details: [
              l10n.scoutOpeningGames(repertoire.games),
              // Sans diapo « Ton plan » (aucun coup ne ressort), son premier
              // coup habituel reste dit ici.
              if (repertoire.mainMove != null && repertoire.target == null && repertoire.avoid == null)
                l10n.scoutMainMove(whiteMove(repertoire.mainMove!.move), percent(repertoire.mainMoveShare)),
            ],
          );

    // « Ton plan » contre une couleur, après ses ouvertures : son premier
    // coup habituel (avec les blancs), échiquier qui joue la suite
    // conseillée (coup à viser, à défaut à éviter) et le conseil. null si
    // aucun coup ne ressort.
    StorySlide? planSlide(ColorRepertoire repertoire, String label, String? tip, {required bool flipped}) {
      final advice = repertoire.target ?? repertoire.avoid;
      if (advice == null || tip == null) return null;
      final main = repertoire.mainMove;
      return StorySlide(
        illustration: ColorPawn(
          white: flipped,
          size: 56,
          semanticLabel: flipped ? l10n.withWhite : l10n.withBlack,
        ),
        label: label,
        highlight: _LineBoard(line: [if (main != null) main.move, advice.move], flipped: flipped),
        details: [
          if (main != null) l10n.scoutMainMove(whiteMove(main.move), percent(repertoire.mainMoveShare)),
        ],
        tip: tip,
      );
    }

    // Diapos qui attendent le calcul des phases.
    final phasesReady = viewModel.phasesReady;
    final phase = viewModel.phaseInsight;
    final time = viewModel.timeInsight;
    StorySlide analyzing(String label, {ValueListenable<double>? progress}) => StorySlide(
          label: label,
          value: l10n.scoutAnalyzing,
          smallValue: true,
          highlight: _AnalysisProgress(progress: progress ?? viewModel.phaseProgress),
        );
    StorySlide notEnough(String label) => StorySlide(label: label, value: l10n.scoutNotEnough, smallValue: true);

    String phaseName(GamePhase value) => switch (value) {
          GamePhase.opening => l10n.phaseOpening,
          GamePhase.middlegame => l10n.phaseMiddlegame,
          GamePhase.endgame => l10n.phaseEndgame,
        };
    String phaseTip(PhaseInsight insight) => !insight.notable
        ? l10n.scoutPhaseTipNone
        : switch (insight.weakest!) {
            GamePhase.opening => l10n.scoutPhaseTipOpening,
            GamePhase.middlegame => l10n.scoutPhaseTipMiddlegame,
            GamePhase.endgame => l10n.scoutPhaseTipEndgame,
          };
    String timeTip(TimeInsight insight) => switch (insight.profile) {
          TimeProfile.slow => l10n.scoutTimeTipSlow,
          TimeProfile.balanced => l10n.scoutTimeTipBalanced,
          TimeProfile.fast => l10n.scoutTimeTipFast,
        };
    String? tiltTip(TiltInsight insight) => switch (insight.kind) {
          TiltKind.tilts => l10n.scoutTiltTipTilts,
          TiltKind.resilient => l10n.scoutTiltTipResilient,
          TiltKind.steady => l10n.scoutTiltTipSteady,
          TiltKind.unknown => null,
        };
    String dayPartRow(DayPart part) => switch (part) {
          DayPart.morning => l10n.scoutDayPartMorningRow,
          DayPart.afternoon => l10n.scoutDayPartAfternoonRow,
          DayPart.evening => l10n.scoutDayPartEveningRow,
          DayPart.night => l10n.scoutDayPartNightRow,
        };
    String hoursTip(HoursInsight insight) {
      if (!insight.notable) return l10n.scoutHoursTipNone;
      final rate = percent(insight.byPart[insight.weakest!]!.winRate);
      return switch (insight.weakest!) {
        DayPart.morning => l10n.scoutHoursTipMorning(rate),
        DayPart.afternoon => l10n.scoutHoursTipAfternoon(rate),
        DayPart.evening => l10n.scoutHoursTipEvening(rate),
        DayPart.night => l10n.scoutHoursTipNight(rate),
      };
    }

    String gap(double value) => value > 0 ? '+${percent(value)}' : percent(value);

    // 5. Phase où il gagne le moins ; null sans conclusion (ou calcul en
    // cours).
    StorySlide? phaseSlide;
    if (phase != null && phase.weakest != null) {
      phaseSlide = StorySlide(
        label: l10n.scoutPhaseLabel,
        // Écart trop faible avec son habitude : pas de phase « fragile ».
        value: phase.notable ? phaseName(phase.weakest!) : l10n.scoutPhaseNone,
        highlight: resultsList([
          for (final value in GamePhase.values)
            if (phase.byPhase[value]!.games > 0) (phaseName(value), phase.byPhase[value]!),
        ]),
        details: [l10n.scoutPhaseExplain],
        tip: phaseTip(phase),
      );
    }

    // 6. Gestion du temps ; null sans conclusion (ou calcul en cours).
    StorySlide? timeSlide;
    if (time != null) {
      timeSlide = StorySlide(
        label: l10n.scoutTimeLabel,
        value: switch (time.profile) {
          TimeProfile.slow => l10n.scoutTimeSlow,
          TimeProfile.balanced => l10n.scoutTimeBalanced,
          TimeProfile.fast => l10n.scoutTimeFast,
        },
        details: [
          l10n.scoutTimeMiddlegame(gap(time.gapAtMiddlegame)),
          if (time.gapAtEndgame != null) l10n.scoutTimeEndgame(gap(time.gapAtEndgame!)),
          if (time.losses > 0) l10n.scoutTimeTimeouts(percent(time.timeoutShare)),
        ],
        tip: timeTip(time),
      );
    }

    // 7. Réaction après une défaite ; null sans conclusion.
    final tilt = report.tilt;
    final tiltSlide = tilt.kind == TiltKind.unknown
        ? null
        : StorySlide(
            label: l10n.scoutTiltLabel,
            value: switch (tilt.kind) {
              TiltKind.tilts => l10n.scoutTiltTilts,
              TiltKind.resilient => l10n.scoutTiltResilient,
              _ => l10n.scoutTiltSteady,
            },
            highlight: resultsList([
              (l10n.scoutTiltAfterRow, tilt.afterLoss),
              (l10n.scoutTiltUsualRow, tilt.overall),
            ]),
            details: [l10n.scoutTiltExplain],
            tip: tiltTip(tilt),
          );

    // 8. Selon l'heure (bonus) ; null sans conclusion.
    final hours = report.hours;
    final hoursSlide = hours.weakest == null
        ? null
        : StorySlide(
            label: l10n.scoutHoursLabel,
            value: !hours.notable
                ? l10n.scoutHoursNone
                : switch (hours.weakest!) {
                    DayPart.morning => l10n.scoutDayPartMorning,
                    DayPart.afternoon => l10n.scoutDayPartAfternoon,
                    DayPart.evening => l10n.scoutDayPartEvening,
                    DayPart.night => l10n.scoutDayPartNight,
                  },
            caption: hours.notable ? l10n.scoutHoursCaption : null,
            highlight: resultsList([
              for (final part in DayPart.values)
                if (hours.byPart[part]!.games > 0) (dayPartRow(part), hours.byPart[part]!),
            ]),
            details: [l10n.scoutHoursExplain],
            tip: hoursTip(hours),
          );

    final cadenceTip = l10n.scoutCadenceTipOther(weakest);
    final white = whiteTip();
    final black = blackTip();

    // Il a les blancs : pion blanc, échiquier vu des noirs (côté de son
    // adversaire).
    final whiteSlide = repertoireSlide(report.white, l10n.scoutWhiteLabel, flipped: true);
    final whitePlanSlide = planSlide(report.white, l10n.scoutWhitePlanLabel, white, flipped: true);
    final blackSlide = repertoireSlide(report.black, l10n.scoutBlackLabel, flipped: false);
    final blackPlanSlide = planSlide(report.black, l10n.scoutBlackPlanLabel, black, flipped: false);

    // 5. à 8. Habitudes : une diapo sans conclusion n'est pas affichée.
    // Phase et temps ne sont connus qu'après le calcul des phases : pas
    // proposées s'il y a trop peu de parties pour conclure ; « analyse en
    // cours » pendant le calcul ; ensuite, sans conclusion, retirées sauf
    // si on les a déjà atteintes (la diapo affichée ne doit pas changer).
    // Ses gaffes, après les ouvertures (du général au précis) : analysées
    // en arrière-plan dès l'ouverture de la page ; « analyse en cours »
    // tant qu'il n'y a pas assez de parties pour conclure ; sans
    // conclusion à la fin, retirée sauf si on l'a déjà atteinte.
    final openingSlides = [whiteSlide, whitePlanSlide, blackSlide, blackPlanSlide].nonNulls.toList();
    final blunderIndex = 2 + openingSlides.length;
    final blunderInsight = viewModel.blunderInsight;
    final StorySlide? blunderSlide = !viewModel.analyzesBlunders
        ? null
        : blunderInsight != null
            ? _blunderSlide(l10n, blunderInsight, percent)
            : !viewModel.blundersDone
                ? analyzing(l10n.scoutBlundersLabel, progress: viewModel.blunderProgress)
                : blunderIndex <= viewModel.furthestSlide
                    ? notEnough(l10n.scoutBlundersLabel)
                    : null;

    final habits = <StorySlide>[];
    final firstHabit = blunderIndex + (blunderSlide == null ? 0 : 1);
    void addAfterPhases(StorySlide? slide, String label, {required bool possible}) {
      if (!possible) return;
      if (!phasesReady) {
        habits.add(analyzing(label));
      } else if (slide != null) {
        habits.add(slide);
      } else if (firstHabit + habits.length <= viewModel.furthestSlide) {
        habits.add(notEnough(label));
      }
    }

    addAfterPhases(phaseSlide, l10n.scoutPhaseLabel, possible: report.phasesPossible);
    addAfterPhases(timeSlide, l10n.scoutTimeLabel, possible: report.timePossible);
    if (tiltSlide != null) habits.add(tiltSlide);
    if (hoursSlide != null) habits.add(hoursSlide);

    final formText = switch (form.level) {
      FormLevel.collapse => l10n.scoutFormCollapse,
      FormLevel.slump => l10n.scoutFormSlump,
      FormLevel.steady => l10n.scoutFormSteady,
      FormLevel.good => l10n.scoutFormGood,
      FormLevel.legendary => l10n.scoutFormLegendary,
    };

    final slides = <StorySlide>[
      // 1. Présentation : cadence analysée (la plus jouée) et cadence la
      // moins réussie, pour comprendre tout de suite le choix.
      StorySlide(
        illustration: PlayerAvatar(username: username, url: viewModel.avatarUrl, size: 72),
        label: l10n.scoutIntroTitle(username),
        value: l10n.scoutIntroTimeClass(report.timeClass),
        // Roulette façon casino qui s'arrête sur la cadence analysée (comme
        // « ta cadence préférée » du bilan), puis le reste de la diapo.
        valueWidget: spinIndex < 0
            ? null
            : TimeClassRoulette(
                options: [for (final t in ScoutingService.timeClasses) l10n.scoutIntroTimeClass(t)],
                selected: spinIndex,
              ),
        revealAfter: spinIndex < 0 ? null : TimeClassRoulette.duration,
        details: [
          report.isMain
              ? l10n.scoutIntroBase(report.games, focus, report.period.days)
              : l10n.scoutIntroBaseChosen(report.games, focus, report.period.days),
          if (switch (cadence.kind) {
            CadenceCase.single => l10n.scoutCadenceSingle,
            CadenceCase.focusOnly => null,
            CadenceCase.same => report.isMain
                ? l10n.scoutCadenceSame(percent(cadence.weakestResults.winRate))
                : l10n.scoutCadenceSameChosen(percent(cadence.weakestResults.winRate)),
            CadenceCase.other => cadence.byWinRate
                ? l10n.scoutCadenceOther(weakest, percent(cadence.weakestResults.winRate), cadence.weakestResults.games)
                : l10n.scoutCadenceOtherRating(weakest, cadence.weakestResults.games),
            CadenceCase.otherFewGames => l10n.scoutCadenceFewGames(weakest, cadence.weakestResults.games),
          }
              case final line?)
            line,
        ],
        tip: switch (cadence.kind) {
          CadenceCase.single || CadenceCase.focusOnly => null,
          CadenceCase.same => l10n.scoutCadenceTipSame(focus),
          CadenceCase.other => cadenceTip,
          CadenceCase.otherFewGames => l10n.scoutCadenceTipFewGames(weakest),
        },
        // Cadence analysée au choix.
        action: timeClassChoice,
      ),
      // 2. Forme du moment.
      StorySlide(
        // Les pièces défilent jusqu'à celle de sa forme ; le verdict et le
        // reste de la diapo apparaissent ensuite.
        illustration: FormPieceRoulette(level: form.level),
        label: l10n.scoutFormLabel,
        value: formText,
        valueWidget: _AfterDelay(delay: FormPieceRoulette.duration, child: Text(formText)),
        revealAfter: FormPieceRoulette.duration,
        // Résultats, période et classement, puis part de victoires et points
        // Elo gagnés ou perdus en pastilles : vert au-dessus de 50 % / en
        // hausse, rouge en dessous / en baisse, gris à l'équilibre.
        highlight: Builder(
          builder: (context) {
            final lineStyle = Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: DefaultTextStyle.of(context).style.color);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ResultBadges(wins: form.recent.wins, draws: form.recent.draws, losses: form.recent.losses),
                const SizedBox(height: 12),
                Text(l10n.scoutFormRecentGames(form.recent.games), style: lineStyle, textAlign: TextAlign.center),
                if (form.currentRating case final rating?) ...[
                  const SizedBox(height: 12),
                  Text(l10n.scoutFormCurrentRating(focus, rating), style: lineStyle, textAlign: TextAlign.center),
                ],
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ResultBadge(
                      l10n.recapWinRateBadge(percent(form.recent.winRate)),
                      _trendColor((form.recent.winRate - 0.5).sign),
                    ),
                    if (form.ratingChange case final change?)
                      ResultBadge(
                        l10n.scoutFormPointsBadge(change > 0 ? '+$change' : '$change', change.abs()),
                        _trendColor(change.sign.toDouble()),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
        tip: formTip(),
      ),
      // 3. et 4. Ouvertures : à quoi s'attendre, et le coup à jouer.
      // Ses ouvertures avec chaque couleur, puis ton plan contre elle.
      if (whiteSlide != null) whiteSlide,
      if (whitePlanSlide != null) whitePlanSlide,
      if (blackSlide != null) blackSlide,
      if (blackPlanSlide != null) blackPlanSlide,
      // Ses gaffes.
      if (blunderSlide != null) blunderSlide,
      // 5. à 8. Phase, temps, réaction après une défaite, heure.
      ...habits,
    ];

    // Plan de jeu : un conseil par ligne (icône, sujet, conseil) ; un appui
    // ramène à la diapo qui le détaille.
    final focusBlunder = blunderInsight?.focus;
    _PlanItem planItem(ScoutingTip tip) {
      final (icon, topic, text, target) = switch (tip) {
        ScoutingTip.cadence => (const Icon(Icons.bolt), l10n.scoutPlanTopicCadence, cadenceTip, slides.first),
        ScoutingTip.whiteTarget || ScoutingTip.whiteAvoid => (
            const ColorPawn(white: true, size: 26),
            l10n.scoutPlanTopicAsBlack,
            white!,
            whitePlanSlide,
          ),
        ScoutingTip.blackTarget || ScoutingTip.blackAvoid => (
            const ColorPawn(white: false, size: 26),
            l10n.scoutPlanTopicAsWhite,
            black!,
            blackPlanSlide,
          ),
        ScoutingTip.blunders => (
            const Icon(Icons.warning_amber_rounded),
            l10n.scoutPlanTopicBlunders,
            _blunderTip(l10n, focusBlunder!),
            blunderSlide,
          ),
        ScoutingTip.phase => (const Icon(Icons.trending_down), l10n.scoutPlanTopicPhase, phaseTip(phase!), phaseSlide),
        ScoutingTip.time => (const Icon(Icons.timer_outlined), l10n.scoutPlanTopicTime, timeTip(time!), timeSlide),
        ScoutingTip.tilt => (
            const Icon(Icons.psychology_outlined),
            l10n.scoutPlanTopicTilt,
            tiltTip(report.tilt)!,
            tiltSlide,
          ),
        ScoutingTip.hours => (const Icon(Icons.schedule), l10n.scoutPlanTopicHours, hoursTip(report.hours), hoursSlide),
        ScoutingTip.form => (const Icon(Icons.show_chart), l10n.scoutPlanTopicForm, formTip(), slides[1]),
      };
      final index = target == null ? -1 : slides.indexOf(target);
      return _PlanItem(icon: icon, topic: topic, text: text, slide: index < 0 ? null : index);
    }

    return [
      ...slides,
      StorySlide(
        label: l10n.scoutPlanLabel,
        value: l10n.scoutPlanTitle,
        highlight: _PlanList(items: [
          for (final tip in ScoutingService.plan(report, phase: phase, time: time, blunders: focusBlunder))
            planItem(tip),
        ]),
        action: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            seeStats,
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => sharePlayer(context, username, page: PlayerPage.scout, timeClass: this.timeClass),
              icon: const Icon(Icons.share_outlined),
              label: Text(l10n.share),
            ),
          ],
        ),
      ),
    ];
  }
}

/// Actions de la diapo de présentation : bouton vers la cadence la plus
/// faible, puis choix de la cadence ; null s'il n'y a ni l'un ni l'autre.
/// Lignes de résultats : nom, barre (victoires, nulles, défaites), puis
/// parties et taux de victoire.
class _ResultsList extends StatelessWidget {
  final List<(String, GameResults)> rows;
  final String Function(GameResults results) results;

  const _ResultsList({required this.rows, required this.results});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (name, row) in rows)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                const SizedBox(height: 4),
                ResultBar(wins: row.wins, draws: row.draws, losses: row.losses, width: 180),
                const SizedBox(height: 2),
                Text(results(row), style: const TextStyle(fontSize: 13), textAlign: TextAlign.center),
              ],
            ),
          ),
      ],
    );
  }
}

/// Une de ses gaffes, vue du côté de son adversaire : flèche rouge pour sa
/// gaffe, verte pour la réponse qui la punit, écrites dessous.
class _BlunderExample extends StatelessWidget {
  final GameBlunder example;

  const _BlunderExample({required this.example});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final blunder = example.blunder;
    final letters = l10n.sanPieceLetters;
    String? numbered(String fen, String? uci, int ply) {
      if (uci == null) return null;
      final san = BlunderService.san(fen, uci);
      return san == null ? null : OpeningImprovementService.numbered(ply, san, letters: letters);
    }

    final played = numbered(blunder.fen, blunder.uci, blunder.ply) ?? blunder.uci;
    final after = BlunderService.fenAfter(blunder.fen, blunder.uci);
    final reply = after == null ? null : numbered(after, blunder.replyUci, blunder.ply + 1);
    BoardArrow? arrow(String? uci, Color color) =>
        uci == null || uci.length < 4 ? null : BoardArrow(uci.substring(0, 2), uci.substring(2, 4), color);
    final color = DefaultTextStyle.of(context).style.color;
    Widget line(Color mark, String text) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 14, height: 6, decoration: BoxDecoration(color: mark, borderRadius: BorderRadius.circular(3))),
              const SizedBox(width: 8),
              Flexible(
                child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: _OpeningPage.boardSize,
          child: ChessBoardView(
            fen: blunder.fen,
            // Vu du côté de son adversaire (celui qui punit).
            flipped: example.game.playerColor == 'white',
            arrows: [
              for (final a in [arrow(blunder.replyUci, AppTheme.boardBestArrow), arrow(blunder.uci, AppTheme.boardMistakeArrow)])
                if (a != null) a,
            ],
            semanticLabel: l10n.scoutBlunderBoard(played, reply ?? ''),
          ),
        ),
        line(AppTheme.boardMistakeArrow, l10n.scoutBlunderPlayed(played)),
        if (reply != null) line(AppTheme.boardBestArrow, l10n.scoutBlunderPunish(reply)),
      ],
    );
  }
}

/// Page du carrousel des gaffes : type de gaffe, sa part de toutes ses
/// gaffes (jauge), un exemple sur l'échiquier et le conseil.
class _BlunderPage extends StatelessWidget {
  final String title;
  final double share;
  final String shareText;
  final GameBlunder example;
  final String tip;

  const _BlunderPage({
    required this.title,
    required this.share,
    required this.shareText,
    required this.example,
    required this.tip,
  });

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        const SizedBox(height: 8),
        SizedBox(
          width: _OpeningPage.boardSize,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: share.clamp(0.0, 1.0),
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.2),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(shareText, style: const TextStyle(fontSize: 13), textAlign: TextAlign.center),
        const SizedBox(height: 10),
        _BlunderExample(example: example),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            tip,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

/// Échiquier qui joue [line] en boucle, avec la suite écrite dessous.
class _LineBoard extends StatelessWidget {
  final List<String> line;
  final bool flipped;

  const _LineBoard({required this.line, required this.flipped});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final moves = OpeningImprovementService.formatLine(line, letters: l10n.sanPieceLetters);
    final color = DefaultTextStyle.of(context).style.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: _OpeningPage.boardSize,
          child: OpeningLineBoard(line: line, flipped: flipped, semanticLabel: l10n.recapOpeningMoves(moves)),
        ),
        const SizedBox(height: 4),
        Text(
          moves,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color?.withValues(alpha: 0.85)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Une page du carrousel des ouvertures : nom, échiquier qui rejoue la
/// suite la plus jouée (écrite dessous), barre des résultats et conseil.
class _OpeningPage extends StatelessWidget {
  final String title;
  final List<String> line;
  final bool flipped;
  final GameResults results;
  final String resultsText;
  final String advice;

  const _OpeningPage({
    required this.title,
    required this.line,
    required this.flipped,
    required this.results,
    required this.resultsText,
    required this.advice,
  });

  /// Largeur de l'échiquier : assez grand pour suivre les pièces, sans
  /// trop allonger la diapositive sur mobile.
  static const double boardSize = 200;

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
        if (line.isNotEmpty) ...[
          const SizedBox(height: 10),
          _LineBoard(line: line, flipped: flipped),
        ],
        const SizedBox(height: 10),
        ResultBar(wins: results.wins, draws: results.draws, losses: results.losses, width: boardSize),
        const SizedBox(height: 2),
        Text(resultsText, style: const TextStyle(fontSize: 13), textAlign: TextAlign.center),
        const SizedBox(height: 10),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            advice,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: color, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

/// Avancement du calcul des phases des parties.
class _AnalysisProgress extends StatelessWidget {
  final ValueListenable<double> progress;

  const _AnalysisProgress({required this.progress});

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color;
    return SizedBox(
      width: 180,
      child: ValueListenableBuilder<double>(
        valueListenable: progress,
        builder: (context, value, _) => LinearProgressIndicator(
          value: value,
          color: color,
          backgroundColor: color?.withValues(alpha: 0.25),
          minHeight: 6,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}

/// Conseils du plan de jeu, numérotés.
/// Un conseil du plan de jeu : icône, sujet, conseil, et la diapo qui le
/// détaille (null : aucune).
class _PlanItem {
  final Widget icon;
  final String topic;
  final String text;
  final int? slide;

  const _PlanItem({required this.icon, required this.topic, required this.text, this.slide});
}

/// Conseils du plan de jeu : une ligne par conseil (icône, sujet en petit,
/// conseil) ; un appui sur une ligne ramène à sa diapo.
///
/// Hauteur limitée à ce qui laisse visibles le titre et les boutons de la
/// diapo : au-delà, les conseils défilent dans leur zone (barre de
/// défilement seulement dans ce cas).
class _PlanList extends StatefulWidget {
  final List<_PlanItem> items;

  const _PlanList({required this.items});

  /// Hauteur de l'écran prise par le reste de la diapo (barre du haut,
  /// marges, titre, boutons, flèches) ; hauteur minimale de la zone.
  static const double reserved = 430;
  static const double minHeight = 200;

  @override
  State<_PlanList> createState() => _PlanListState();
}

class _PlanListState extends State<_PlanList> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final items = widget.items;
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final maxHeight = math.max(_PlanList.minHeight, MediaQuery.sizeOf(context).height - _PlanList.reserved);
    final list = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              button: item.slide != null,
              hint: item.slide != null ? l10n.scoutPlanSeeSlide : null,
              child: Material(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  // Sans diapo : l'appui garde son effet habituel (avancer).
                  onTap: item.slide == null ? null : () => StorySlides.goTo(context, item.slide!),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                    child: Row(
                      children: [
                        IconTheme(
                          data: IconThemeData(color: color, size: 26),
                          child: SizedBox(width: 30, child: Center(child: item.icon)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                item.topic,
                                style: TextStyle(fontSize: 13, color: color.withValues(alpha: 0.8)),
                              ),
                              const SizedBox(height: 2),
                              Text(item.text, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        if (item.slide != null) Icon(Icons.chevron_right, color: color.withValues(alpha: 0.7)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Scrollbar(
        controller: _scroll,
        // Visible seulement quand les conseils dépassent la zone.
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.only(right: 10),
          child: list,
        ),
      ),
    );
  }
}

/// [child] invisible (place gardée) pendant [delay], puis en fondu ; tout
/// de suite avec « réduire les animations ».
class _AfterDelay extends StatelessWidget {
  final Duration delay;
  final Widget child;

  const _AfterDelay({required this.delay, required this.child});

  static const Duration _fade = Duration(milliseconds: 300);

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) return child;
    final share = delay.inMilliseconds / (delay + _fade).inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: delay + _fade,
      builder: (context, t, child) =>
          Opacity(opacity: Curves.easeOut.transform(((t - share) / (1 - share)).clamp(0.0, 1.0)), child: child),
      child: child,
    );
  }
}

/// Couleur de pastille selon le sens : vert (> 0), rouge (< 0), gris (0).
Color _trendColor(double sign) => sign > 0
    ? AppTheme.winBadge
    : sign < 0
        ? AppTheme.lossBadge
        : AppTheme.drawBadge;
