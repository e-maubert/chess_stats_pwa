import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:chess_stats_pwa/l10n/app_localizations.dart';

import '../models/country_game.dart';
import '../services/country_name_service.dart';
import '../services/game_repository.dart';
import '../services/opening_improvement_service.dart';
import '../services/opening_name_service.dart';
import '../services/player_avatar_service.dart';
import '../services/external_link_service.dart';
import '../services/recap_service.dart';
import '../viewmodels/recap_viewmodel.dart';
import '../services/player_link_service.dart';
import '../theme/app_theme.dart';
import '../widgets/activity_calendar.dart';
import '../widgets/form_piece.dart';
import '../widgets/hour_dial.dart';
import '../widgets/opening_line_board.dart';
import '../widgets/player_app_bar_title.dart';
import '../widgets/rating_curve.dart';
import '../widgets/result_badges.dart';
import '../widgets/share_player.dart';
import '../widgets/stat_tiles.dart';
import '../widgets/stats_filter_selectors.dart';
import '../widgets/story_slides.dart';
import '../widgets/streak_ladder.dart';
import '../widgets/theme_toggle_button.dart';
import '../widgets/time_class_roulette.dart';
import 'stats_screen.dart';

/// Bilan du dernier mois, en diapositives, entre la recherche et la page
/// des stats. Ordre « en entonnoir » : du plus général (parties jouées) au
/// plus fin (point faible).
class RecapScreen extends StatelessWidget {
  final String username;
  final List<CountryGame> games;

  /// [games] viennent d'être téléchargées : pas de mise à jour.
  final bool upToDate;

  /// Bilan revu depuis la page des stats : en sortir y ramène.
  final bool replay;

  /// Lecture d'un profil (photo, pays ; par défaut sur chess.com, gardé le
  /// temps de la session).
  final Future<PublicProfile?> Function(String username)? loadProfile;

  const RecapScreen({
    super.key,
    required this.username,
    required this.games,
    this.upToDate = false,
    this.replay = false,
    this.loadProfile,
  });

  static final PlayerAvatarService _avatars = PlayerAvatarService();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => RecapViewModel(
        context.read<GameRepository>(),
        username,
        games: games,
        upToDate: upToDate,
        loadProfile: loadProfile ?? _avatars.profile,
      ),
      child: Consumer<RecapViewModel>(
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
                child: Stack(
                  children: [
                    // Émojis de la série tracés invisibles dès la 1re diapo :
                    // sur le web, leur police se charge avant qu'on y arrive.
                    Positioned(
                      left: 0,
                      top: 0,
                      child: ExcludeSemantics(
                        child: IgnorePointer(
                          child: Opacity(opacity: 0, child: Text(_preloadedEmojis(viewModel))),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: StorySlides(
                        slides: _slides(context, l10n, viewModel.recap, viewModel.avatarUrl,
                            viewModel.country, viewModel.opponentProfile, openStats),
                        onFinished: openStats,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Remplace le bilan par la page des stats : le retour ramène à la
  /// recherche. Bilan revu depuis les stats : simple retour.
  void _openStats(BuildContext context, RecapViewModel viewModel) {
    if (replay) {
      Navigator.pop(context);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        settings: RouteSettings(name: PlayerLinkService.path(username)),
        builder: (_) => StatsScreen(
          username: username,
          initialGames: viewModel.games,
          upToDate: viewModel.upToDate,
        ),
      ),
    );
  }

  List<StorySlide> _slides(
    BuildContext context,
    AppLocalizations l10n,
    PlayerRecap? recap,
    String? avatarUrl,
    String? country,
    PublicProfile? Function(String opponent) opponentProfile,
    VoidCallback openStats,
  ) {
    final locale = Localizations.localeOf(context).toString();
    final percentFormat = NumberFormat.percentPattern(locale);
    String percent(double value) => percentFormat.format(value);
    String opening(String family) =>
        l10n.openingFamilyName(OpeningNameService.key(family), OpeningNameService.fallback(family));

    final outro = StorySlide(
      label: recap == null ? null : l10n.recapOutroLabel,
      value: recap == null ? l10n.recapEmptyTitle : l10n.recapOutroTitle,
      action: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.tonal(onPressed: openStats, child: Text(l10n.recapSeeStats)),
          if (recap != null) ...[
            const SizedBox(height: 12),
            // Moment où l'on a envie de partager : lien vers ce bilan.
            FilledButton.tonalIcon(
              onPressed: () => sharePlayer(context, username, page: PlayerPage.recap),
              icon: const Icon(Icons.share_outlined),
              label: Text(l10n.share),
            ),
          ],
        ],
      ),
    );
    if (recap == null) return [outro];

    final slides = <StorySlide>[
      StorySlide(
        illustration: _PlayerAvatar(username: username, url: avatarUrl),
        label: l10n.recapIntroLabel,
        value: l10n.recapIntroTitle(username),
        details: [l10n.recapIntroHint],
      ),
      // 1. Vue d'ensemble.
      StorySlide(
        label: l10n.recapGamesLabel,
        value: '${recap.games}',
        countTo: recap.games.toDouble(),
        countFormat: _whole,
        // Calendrier des 30 jours qui s'allume avec le compteur.
        valueExtra: recap.lastDay == null || recap.dailyGames.isEmpty
            ? null
            : ActivityCalendar(
                dailyGames: recap.dailyGames,
                lastDay: recap.lastDay!,
                duration: StorySlides.countDuration,
              ),
        caption: _volumePhrase(l10n, recap.games),
        // Jours actifs, plus longue suite de jours joués, temps de jeu.
        highlight: _activityTiles(l10n, recap),
      ),
      // 2. Résultats.
      StorySlide(
        label: l10n.recapScoreLabel,
        value: percent(recap.winRate),
        countTo: recap.winRate,
        countFormat: percent,
        caption: l10n.recapScoreCaption,
        highlight: ResultBadges(wins: recap.wins, draws: recap.draws, losses: recap.losses),
        details: [_scorePhrase(l10n, recap.score)],
      ),
    ];

    // 3. Cadence et classement.
    // Roulette des cadences qui s'arrête sur la plus jouée, puis la courbe
    // du classement (ou, sans courbe, le niveau des adversaires).
    if (recap.favoriteTimeClass != null) {
      slides.add(_timeClassSlide(l10n, recap));
    }

    // 4. Meilleurs moments : la plus longue série de victoires (pastilles,
    // dates, points gagnés) et la plus belle victoire ; la diapositive
    // existe dès qu'il y a une victoire, avec ce qui a du sens.
    final bestWin = recap.bestWin;
    final bestWinCard = bestWin == null
        ? null
        : _BestWinCard(
            win: bestWin,
            avatarUrl: opponentProfile(bestWin.opponent)?.avatarUrl,
            showTitle: recap.longestWinStreak >= 2,
          );
    final streak = recap.winStreak;
    if (recap.longestWinStreak >= 2 && streak != null) {
      String day(DateTime date) => DateFormat.MMMMd(locale).format(date);
      final gain = streak.ratingGain;
      final count = recap.longestWinStreak;
      final tierCaptions = [
        l10n.recapStreakTier0,
        l10n.recapStreakTier1,
        l10n.recapStreakTier2,
        l10n.recapStreakTier3,
        l10n.recapStreakTier4,
        l10n.recapStreakTier5,
        l10n.recapStreakTier6,
      ];
      final next = StreakTiers.nextWithinReach(count);
      slides.add(StorySlide(
        label: l10n.recapStreakLabel,
        value: '${recap.longestWinStreak}',
        countTo: recap.longestWinStreak.toDouble(),
        countFormat: _whole,
        // Défilement régulier et plus lent : chaque palier reste visible.
        countDuration: StreakLadder.durationFor(count),
        countCurve: Curves.linear,
        // Le nombre s'échauffe avec les paliers : orange puis or.
        countStyle: (value) => AppTheme.streakTierStyle(StreakTiers.of(value.round())),
        valueExtra: StreakLadder(streak: count, duration: StreakLadder.durationFor(count)),
        caption: tierCaptions[StreakTiers.of(count)],
        highlight: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (gain != null && gain > 0) ...[
              ResultBadge(l10n.recapStreakGain('+$gain'), AppTheme.winBadge),
              const SizedBox(height: 16),
            ],
            if (bestWinCard != null) bestWinCard,
          ],
        ),
        details: [
          if (streak.start != null && streak.end != null)
            streak.start == streak.end
                ? l10n.recapStreakDay(day(streak.start!))
                : l10n.recapStreakDays(day(streak.start!), day(streak.end!)),
          if (streak.ongoing) l10n.recapStreakOngoing,
          if (next != null) l10n.recapStreakNextTier(StreakLadder.emojis[next], StreakTiers.thresholds[next]),
        ],
      ));
    } else if (bestWinCard != null) {
      slides.add(StorySlide(label: l10n.recapBestWinLabel, highlight: bestWinCard));
    }

    // 5. Ouvertures : la fétiche de chaque couleur assez jouée (une colonne
    // par couleur), puis l'arme secrète.
    final favorites = [recap.favoriteWhite, recap.favoriteBlack].nonNulls.toList();
    if (favorites.isNotEmpty) {
      slides.add(StorySlide(
        label: l10n.recapOpeningLabel,
        highlight: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final (i, favorite) in favorites.indexed) ...[
              if (i > 0) const SizedBox(width: 16),
              Flexible(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 220),
                  child: _OpeningColumn(
                    opening: favorite,
                    name: opening(favorite.family),
                    percent: percent(favorite.winRate),
                    badgeColor: _toneColor(RecapService.winRateTone(favorite.winRate)),
                    showPawn: true,
                  ),
                ),
              ),
            ],
          ],
        ),
      ));
    }
    if (recap.bestOpening != null) {
      slides.add(
          _openingSlide(l10n, l10n.recapBestOpeningLabel, recap.bestOpening!, opening, percent, AppTheme.winBadge));
    }

    // 6. Habitudes de jeu.
    if (recap.favoriteHour != null) {
      final hour = recap.favoriteHour!;
      slides.add(StorySlide(
        label: l10n.recapHourLabel,
        value: l10n.recapHourValue(hour),
        // L'horloge tourne de 0 h jusqu'à l'heure préférée.
        countTo: hour.toDouble(),
        countFormat: (value) => l10n.recapHourValue(value.round()),
        // Cadran des 24 heures : l'aiguille tourne avec le compteur.
        valueExtra: recap.hours.isEmpty
            ? null
            : HourDial(
                games: [for (final h in recap.hours) h.games],
                favorite: hour,
                duration: StorySlides.countDuration,
                hourLabel: l10n.recapHourValue,
              ),
        caption: _hourPhrase(l10n, hour),
        // Meilleure heure, heure à éviter, journée record.
        highlight: _hourTiles(l10n, recap, locale, percent),
      ));
    }

    // 7. Adversaire le plus affronté.
    final opponent = recap.topOpponent;
    if (opponent != null) {
      final verdicts = {
        RivalVerdict.dominating: l10n.recapRivalDominating,
        RivalVerdict.ahead: l10n.recapRivalAhead,
        RivalVerdict.even: l10n.recapRivalEven,
        RivalVerdict.behind: l10n.recapRivalBehind,
        RivalVerdict.nemesis: l10n.recapRivalNemesis,
      };
      slides.add(StorySlide(
        label: l10n.recapOpponentLabel,
        value: opponent.name,
        valueWidget: _RivalScoreboard(
          record: opponent,
          username: username,
          avatarUrl: avatarUrl,
          country: country,
          opponentProfile: opponentProfile(opponent.name),
        ),
        revealAfter: _RivalScoreboard.duration,
        caption: verdicts[opponent.verdict],
        highlight: ResultBadges(wins: opponent.wins, draws: opponent.draws, losses: opponent.losses),
        details: [l10n.recapOpponentGames(opponent.games)],
      ));
    }

    // 8. Point faible : l'ouverture assez jouée la moins réussie.
    if (recap.weakOpening != null) {
      slides.add(
          _openingSlide(l10n, l10n.recapWeakOpeningLabel, recap.weakOpening!, opening, percent, AppTheme.lossBadge));
    }

    return slides..add(outro);
  }

  /// Diapositive d'une ouverture (arme secrète, point faible) : son nom, sa
  /// couleur, l'échiquier qui en joue les premiers coups, le nombre de
  /// parties et la part de victoires dans une pastille [badgeColor].
  static StorySlide _openingSlide(
    AppLocalizations l10n,
    String label,
    RecapOpening recapOpening,
    String Function(String) opening,
    String Function(double) percent,
    Color badgeColor,
  ) =>
      StorySlide(
        label: label,
        value: opening(recapOpening.family),
        caption: recapOpening.white ? l10n.withWhite : l10n.withBlack,
        highlight: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (recapOpening.line.isNotEmpty) ...[
                _OpeningBoard(opening: recapOpening),
                const SizedBox(height: 12),
              ],
              _GamesAndRate(games: recapOpening.games, percent: percent(recapOpening.winRate), badgeColor: badgeColor),
            ],
          ),
        ),
      );

  /// Cadences de la roulette, dans l'ordre du rouleau.
  static const List<String> _rouletteTimeClasses = ['bullet', 'blitz', 'rapid', 'daily'];

  static String _timeClassName(AppLocalizations l10n, String timeClass) =>
      timeClass == 'daily' ? l10n.recapTimeClassDaily : FilterLabels.timeClass(timeClass, l10n);

  /// « Ta cadence préférée » : roulette, puis courbe du classement en fin
  /// de journée et variation en pastille ; sans courbe (parties non
  /// classées, une seule journée), les chiffres en texte ou le niveau des
  /// adversaires.
  static StorySlide _timeClassSlide(AppLocalizations l10n, PlayerRecap recap) {
    final timeClass = recap.favoriteTimeClass!;
    final selected = _rouletteTimeClasses.indexOf(timeClass);
    final change = recap.ratingChange;
    final curve = recap.ratingCurve;
    final changeText = change == null ? null : l10n.recapRatingChange(change > 0 ? '+$change' : '$change');
    return StorySlide(
      label: l10n.recapTimeClassLabel,
      value: _timeClassName(l10n, timeClass),
      valueWidget: selected < 0
          ? null
          : TimeClassRoulette(
              options: [for (final t in _rouletteTimeClasses) _timeClassName(l10n, t)],
              selected: selected,
            ),
      revealAfter: selected < 0 ? null : TimeClassRoulette.duration,
      highlight: !recap.hasRatingCurve
          ? null
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ...[
                  RatingCurve(
                    ratings: [for (final point in curve) point.rating],
                    // Tracée une fois la roulette arrêtée et la diapositive
                    // apparue.
                    delay: TimeClassRoulette.duration + const Duration(milliseconds: 300),
                    semanticLabel: l10n.recapRatingCurve(
                      curve.first.rating,
                      curve.last.rating,
                      curve.map((p) => p.rating).reduce((a, b) => a < b ? a : b),
                      recap.peakRating!,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (change != null)
                    ResultBadge(
                      changeText!,
                      change > 0
                          ? AppTheme.winBadge
                          : change < 0
                              ? AppTheme.lossBadge
                              : AppTheme.drawBadge,
                    ),
                ],
              ],
            ),
      details: [
        l10n.recapGamesCount(recap.favoriteTimeClassGames),
        if (!recap.hasRatingCurve) ...[
          if (changeText != null) changeText,
          if (recap.peakRating != null) l10n.recapPeakRating(recap.peakRating!),
          if (change == null && recap.opponentAverage != null) ...[
            l10n.recapOpponentLevel(recap.opponentAverage!),
            if (recap.strongestOpponent! > recap.opponentAverage!)
              l10n.recapStrongestOpponent(recap.strongestOpponent!),
          ],
        ],
      ],
    );
  }

  /// Nombre entier en cours de défilement (effet compteur).
  static String _whole(double value) => '${value.round()}';

  /// Tuiles de l'heure : meilleure heure (vert) et heure à éviter (rouge),
  /// avec leur score, et journée record (à partir de 2 parties). null sans
  /// tuile.
  static Widget? _hourTiles(AppLocalizations l10n, PlayerRecap recap, String locale, String Function(double) percent) {
    final best = recap.bestHour;
    final worst = recap.worstHour;
    final day = recap.busiestDay;
    final tiles = <StatTile>[
      if (best != null)
        (
          icon: Icons.trending_up,
          value: l10n.recapHourValue(best.hour),
          label: l10n.recapTileBestHour(percent(best.score)),
          accent: AppTheme.winBadge,
        ),
      if (worst != null)
        (
          icon: Icons.trending_down,
          value: l10n.recapHourValue(worst.hour),
          label: l10n.recapTileWorstHour(percent(worst.score)),
          accent: AppTheme.lossBadge,
        ),
      if (day != null && recap.busiestDayGames >= 2)
        (
          icon: Icons.emoji_events_outlined,
          value: '${recap.busiestDayGames}',
          label: l10n.recapTileBusiestDay(DateFormat.MMMEd(locale).format(day)),
          accent: null,
        ),
    ];
    // Moins de 3 tuiles : le jour de la semaine préféré complète.
    final weekday = recap.favoriteWeekday;
    if (tiles.length < 3 && weekday != null) {
      tiles.add((
        icon: Icons.event_available,
        // 5 janvier 2026 = lundi : jour [weekday] de cette semaine-là.
        value: DateFormat.E(locale).format(DateTime(2026, 1, 4 + weekday)),
        label: l10n.recapTileFavoriteWeekday,
        accent: null,
      ));
    }
    return tiles.isEmpty ? null : StatTiles(tiles);
  }

  /// Tuiles de l'activité : jours actifs sur 30, plus longue suite de
  /// jours joués (à partir de 3), temps de jeu arrondi à l'heure (en
  /// minutes sous une heure, absent s'il est inconnu). null sans tuile.
  static Widget? _activityTiles(AppLocalizations l10n, PlayerRecap recap) {
    final minutes = recap.playTime.inMinutes;
    final hours = (minutes / 60).round();
    final tiles = <StatTile>[
      if (recap.dailyGames.isNotEmpty)
        (
          icon: Icons.calendar_month,
          accent: null,
          value: '${recap.activeDays}/${recap.dailyGames.length}',
          label: l10n.recapTileActiveDays(recap.activeDays),
        ),
      if (recap.longestActiveRun >= 3)
        (
          icon: Icons.local_fire_department,
          accent: null,
          value: '${recap.longestActiveRun}',
          label: l10n.recapTileActiveRun,
        ),
      if (minutes >= 1)
        (
          icon: Icons.timer_outlined,
          accent: null,
          value: hours >= 1 ? l10n.recapTileHours(hours) : l10n.recapTileMinutes(minutes),
          label: l10n.recapTilePlayTime,
        ),
    ];
    return tiles.isEmpty ? null : StatTiles(tiles);
  }

  /// Émojis tracés invisibles dès la 1re diapositive (sur le web, leur
  /// police se charge avant qu'on arrive à leur diapositive) : paliers de
  /// la série, drapeaux du joueur et de l'adversaire le plus fréquent.
  static String _preloadedEmojis(RecapViewModel viewModel) {
    final opponent = viewModel.recap?.topOpponent;
    final countries = [
      viewModel.country,
      if (opponent != null) viewModel.opponentProfile(opponent.name)?.country,
    ].nonNulls;
    return StreakLadder.emojis.join() + countries.map(CountryNameService.getFlag).join();
  }

  /// Couleur de pastille d'une teinte de [RecapService.winRateTone].
  static Color _toneColor(RateTone tone) => switch (tone) {
        RateTone.good => AppTheme.winBadge,
        RateTone.neutral => AppTheme.drawBadge,
        RateTone.bad => AppTheme.lossBadge,
      };

  // Une phrase par ambiance (voir RecapService) : chaque ambiance pourra
  // aussi avoir sa propre illustration.

  static String _volumePhrase(AppLocalizations l10n, int games) {
    final days = RecapViewModel.period.days;
    return switch (RecapService.volumeMood(games)) {
      VolumeMood.casual => l10n.recapVolumeCasual,
      VolumeMood.regular => l10n.recapVolumeRegular(RecapService.perWeek(games, days)),
      VolumeMood.everyDay => l10n.recapVolumeEveryDay,
      VolumeMood.enthusiast => l10n.recapVolumeEnthusiast(RecapService.perDay(games, days)),
      VolumeMood.nonStop => l10n.recapVolumeNonStop,
    };
  }

  static String _scorePhrase(AppLocalizations l10n, double score) => switch (RecapService.scoreMood(score)) {
        ScoreMood.dominant => l10n.recapScoreDominant,
        ScoreMood.winning => l10n.recapScoreWinning,
        ScoreMood.balanced => l10n.recapScoreBalanced,
        ScoreMood.tough => l10n.recapScoreTough,
        ScoreMood.learning => l10n.recapScoreLearning,
      };

  static String _hourPhrase(AppLocalizations l10n, int hour) => switch (RecapService.hourMood(hour)) {
        HourMood.earlyBird => l10n.recapHourEarlyBird,
        HourMood.morning => l10n.recapHourMorning,
        HourMood.lunch => l10n.recapHourLunch,
        HourMood.afternoon => l10n.recapHourAfternoon,
        HourMood.evening => l10n.recapHourEvening,
        HourMood.nightOwl => l10n.recapHourNightOwl,
      };
}

/// Photo de profil du joueur, ou l'initiale de son pseudo s'il n'en a pas
/// (ou tant qu'elle n'est pas chargée). Couleur : celle du texte de la
/// diapositive.
class _PlayerAvatar extends StatelessWidget {
  final String username;
  final String? url;

  final double size;

  const _PlayerAvatar({required this.username, this.url, this.size = 96});

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final initial = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: color.withValues(alpha: 0.18),
      child: Text(
        username.isEmpty ? '?' : username.characters.first.toUpperCase(),
        style: TextStyle(color: color, fontSize: size * 0.4, fontWeight: FontWeight.w900),
      ),
    );
    final url = this.url;
    return Semantics(
      label: AppLocalizations.of(context)!.recapAvatar(username),
      image: true,
      child: ExcludeSemantics(
        child: Container(
          // Ombre portée plutôt qu'un contour : la photo se détache du fond.
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x59000000), blurRadius: 18, offset: Offset(0, 6))],
          ),
          child: ClipOval(
            child: url == null
                ? initial
                : Image.network(
                    url,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    // Image d'un autre site : balise <img> si le navigateur
                    // refuse de la lire directement.
                    webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                    errorBuilder: (_, __, ___) => initial,
                    frameBuilder: (_, child, frame, synchronous) => synchronous || frame != null ? child : initial,
                  ),
          ),
        ),
      ),
    );
  }
}

/// Nombre de parties, puis part de victoires dans une pastille colorée.
class _GamesAndRate extends StatelessWidget {
  final int games;
  final String percent;
  final Color badgeColor;

  const _GamesAndRate({required this.games, required this.percent, required this.badgeColor});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = DefaultTextStyle.of(context).style.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.recapGamesCount(games),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: color),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        ResultBadge(l10n.recapWinRateBadge(percent), badgeColor),
      ],
    );
  }
}

/// Carte de la plus belle victoire : photo de l'adversaire, son pseudo, son
/// classement et la cadence, et l'écart avec le joueur s'il était mieux
/// classé. Fond translucide de la couleur du texte de la diapositive.
class _BestWinCard extends StatelessWidget {
  final BestWin win;
  final String? avatarUrl;

  /// Titre « Adversaire le plus fort vaincu » dans la carte (inutile quand c'est
  /// déjà le titre de la diapositive).
  final bool showTitle;

  const _BestWinCard({required this.win, this.avatarUrl, this.showTitle = true});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final timeClass = RecapScreen._timeClassName(l10n, win.timeClass);
    final url = win.url;
    final radius = BorderRadius.circular(20);
    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _bestWinContent(l10n, text, color, timeClass),
          // Indique que toute la carte ouvre la partie.
          if (url != null)
            Positioned(
              top: 0,
              right: 0,
              child: Icon(Icons.open_in_new, color: color, size: 20),
            ),
        ],
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: Material(
        color: color.withValues(alpha: 0.12),
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: url == null
            ? card
            : Tooltip(
                message: l10n.recapBestWinOpenGame,
                child: InkWell(
                  onTap: () => openExternalLink(url),
                  child: card,
                ),
              ),
      ),
    );
  }

  Widget _bestWinContent(AppLocalizations l10n, TextTheme text, Color color, String timeClass) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showTitle) ...[
              Text(
                l10n.recapBestWinLabel,
                style: text.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                _PlayerAvatar(username: win.opponent, url: avatarUrl, size: 64),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        win.opponent,
                        style: text.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w900),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        l10n.recapBestWinRating(win.opponentRating, timeClass),
                        style: text.bodyLarge?.copyWith(color: color),
                      ),
                      if (win.gap != null) ...[
                        const SizedBox(height: 6),
                        ResultBadge(l10n.recapBestWinGap(win.gap!), AppTheme.winBadge),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
}

/// Une colonne de « Tes ouvertures fétiches » : pion de la couleur, nom de
/// l'ouverture, chiffres et échiquier.
class _OpeningColumn extends StatelessWidget {
  final RecapOpening opening;
  final String name;
  final String percent;
  final Color badgeColor;
  final bool showPawn;

  const _OpeningColumn({
    required this.opening,
    required this.name,
    required this.percent,
    required this.badgeColor,
    this.showPawn = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final color = DefaultTextStyle.of(context).style.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showPawn) ...[
          ColorPawn(white: opening.white, size: 64, semanticLabel: opening.white ? l10n.withWhite : l10n.withBlack),
          const SizedBox(height: 10),
        ],
        Text(
          name,
          style: text.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w900),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        _GamesAndRate(games: opening.games, percent: percent, badgeColor: badgeColor),
        if (opening.line.isNotEmpty) ...[
          const SizedBox(height: 12),
          _OpeningBoard(opening: opening),
        ],
      ],
    );
  }
}

/// Échiquier qui rejoue la suite la plus jouée de [opening], vu du côté du
/// joueur, avec cette suite écrite dessous.
class _OpeningBoard extends StatelessWidget {
  final RecapOpening opening;

  const _OpeningBoard({required this.opening});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final moves = OpeningImprovementService.formatLine(opening.line, letters: l10n.sanPieceLetters);
    final color = DefaultTextStyle.of(context).style.color;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: OpeningLineBoard(
            line: opening.line,
            flipped: !opening.white,
            semanticLabel: l10n.recapOpeningMoves(moves),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          moves,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color?.withValues(alpha: 0.85)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Face-à-face avec l'adversaire le plus fréquent : les deux photos, le
/// score en points (nulle = ½) qui défile, puis la barre victoires / nulles
/// / défaites qui se remplit. Le côté de l'adversaire (photo, drapeau,
/// pseudo) ouvre son profil chess.com.
class _RivalScoreboard extends StatelessWidget {
  final OpponentRecord record;
  final String username;
  final String? avatarUrl;
  final String? country;
  final PublicProfile? opponentProfile;

  static const Duration duration = Duration(milliseconds: 1200);
  static const double _avatarSize = 72;

  const _RivalScoreboard({
    required this.record,
    required this.username,
    this.avatarUrl,
    this.country,
    this.opponentProfile,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = Theme.of(context).textTheme;
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final nameStyle = text.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700);
    final opponentCountry = opponentProfile?.country;
    // Drapeau devant un nom (rien si le pays est inconnu).
    List<Widget> flag(String? code) => [
          if (code != null) ...[
            Text(CountryNameService.getFlag(code), style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 4),
          ],
        ];
    // Score pendant le défilement : par demi-points.
    String score(double points, double t) => OpponentRecord.formatPoints((points * t * 2).floor() / 2);

    Widget content(double t) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        _PlayerAvatar(username: username, url: avatarUrl, size: _avatarSize),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ...flag(country),
                            Text(l10n.recapRivalYou, style: nameStyle),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Text(
                    '${score(record.points, t)} – ${score(record.opponentPoints, t)}',
                    style: text.headlineLarge?.copyWith(color: color, fontWeight: FontWeight.w900),
                  ),
                ),
                Expanded(
                  child: Tooltip(
                    message: l10n.recapRivalOpenProfile,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => openExternalLink(
                          'https://www.chess.com/member/${Uri.encodeComponent(record.name)}'),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            _PlayerAvatar(
                                username: record.name, url: opponentProfile?.avatarUrl, size: _avatarSize),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ...flag(opponentCountry),
                                Flexible(
                                  child: Text(record.name, style: nameStyle, overflow: TextOverflow.ellipsis),
                                ),
                                const SizedBox(width: 4),
                                Icon(Icons.open_in_new, color: color, size: 16),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _ResultBar(record: record, progress: t),
            const SizedBox(height: 16),
          ],
        );

    final animate = !MediaQuery.of(context).disableAnimations;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: duration,
              curve: Curves.easeOutCubic,
              builder: (context, t, _) => content(t),
            )
          : content(1),
    );
  }
}

/// Barre victoires / nulles / défaites, proportionnelle, qui se remplit
/// de gauche à droite selon [progress].
class _ResultBar extends StatelessWidget {
  final OpponentRecord record;
  final double progress;

  const _ResultBar({required this.record, required this.progress});

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Container(
        height: 12,
        color: color.withValues(alpha: 0.15),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          child: FractionallySizedBox(
            widthFactor: progress,
            child: Row(
              children: [
                for (final (count, tone) in [
                  (record.wins, AppTheme.winBadge),
                  (record.draws, AppTheme.drawBadge),
                  (record.losses, AppTheme.lossBadge),
                ])
                  if (count > 0) Expanded(flex: count, child: Container(color: tone)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
