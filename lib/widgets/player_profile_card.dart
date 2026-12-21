import 'dart:math' as math;

import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../services/player_profile_service.dart';
import '../theme/app_theme.dart';
import '../viewmodels/blunder_stats_viewmodel.dart';
import 'stats_filter_selectors.dart';

/// Carte « Ton profil » (onglet « Axes d'amélioration ») : diagramme en
/// araignée des notes du joueur par phase de jeu et pour la gestion du
/// temps, superposé à la moyenne de ses adversaires dans les mêmes parties,
/// avec le détail du calcul. Sous un ImprovementAnalysisScope.
class PlayerProfileCard extends StatelessWidget {
  const PlayerProfileCard({super.key});

  /// Note au centre du diagramme : 0, les moments décisifs (parts de
  /// parties) pouvant être très bas.
  static const double chartMin = 0;

  static String axisLabel(ProfileAxis axis, AppLocalizations l10n) => switch (axis) {
        ProfileAxis.opening => l10n.profileAxisOpening,
        ProfileAxis.middlegame => l10n.profileAxisMiddlegame,
        ProfileAxis.endgame => l10n.profileAxisEndgame,
        ProfileAxis.conversion => l10n.profileAxisConversion,
        ProfileAxis.defense => l10n.profileAxisDefense,
        ProfileAxis.tactics => l10n.profileAxisTactics,
        ProfileAxis.blunderFree => l10n.profileAxisBlunderFree,
        ProfileAxis.time => l10n.profileAxisTime,
      };

  /// Nom de la branche dans « Point fort » / « À travailler » : « Gaffes »
  /// y deviendrait ambigu (note inversée), d'où « Éviter les gaffes ».
  static String axisGoal(ProfileAxis axis, AppLocalizations l10n) =>
      axis == ProfileAxis.blunderFree ? l10n.profileAxisBlunderFreeGoal : axisLabel(axis, l10n);

  /// Branche notée d'après la précision des coups (les trois phases) ; les
  /// autres sont des moments décisifs.
  static bool isPhase(ProfileAxis axis) => axis.index <= ProfileAxis.endgame.index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final viewModel = context.watch<BlunderStatsViewModel>();
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final timeClass = viewModel.timeClass;
    final profile = viewModel.profile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.profileTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        if (timeClass != null)
          Text(
            l10n.blundersScope(
              timeClass == 'daily' ? l10n.recapTimeClassDaily : FilterLabels.timeClass(timeClass, l10n),
              viewModel.targets.length,
            ),
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
          ),
        const SizedBox(height: 8),
        Text(l10n.profileIntro, style: muted),
        const SizedBox(height: 16),
        if (timeClass == null)
          Text(l10n.openingImprovementNoGames, style: muted)
        else if (viewModel.targets.isEmpty)
          Text(l10n.improvementNoFilteredGames, style: muted)
        else ...[
          if (viewModel.running)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ValueListenableBuilder<double>(
                valueListenable: viewModel.progress,
                builder: (context, value, child) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(value: value > 0 ? value : null),
                    const SizedBox(height: 8),
                    Text(l10n.blundersLoading(viewModel.analysedGames, viewModel.targets.length),
                        style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          if (viewModel.failed) ...[
            Text(l10n.moveQualityError, style: muted),
            TextButton(onPressed: viewModel.start, child: Text(l10n.retry)),
          ],
          if (profile.games > 0) _ProfileBody(profile: profile),
        ],
      ],
    );
  }
}

class _ProfileBody extends StatelessWidget {
  final PlayerProfile profile;

  const _ProfileBody({required this.profile});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final playerColor = scheme.primary;
    final opponentColor = _Radar.opponentColor(scheme);
    final viewModel = context.watch<BlunderStatsViewModel>();
    final timeClass = viewModel.timeClass;
    final level = viewModel.levelScores;
    final levelColor = AppTheme.levelLine(context);
    final chart = AspectRatio(aspectRatio: 1.25, child: _Radar(profile: profile, level: level));
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _Legend(color: playerColor, label: l10n.profileYou),
            _Legend(color: opponentColor, label: l10n.profileOpponents),
            if (level != null) _Legend(color: levelColor, label: l10n.profileLevel),
          ],
        ),
        const SizedBox(height: 12),
        _ScoreTable(profile: profile, level: level),
        if (profile.strongest != null || profile.weakest != null) const SizedBox(height: 12),
        if (profile.strongest case final strong?)
          _Highlight(
            icon: Icons.trending_up,
            color: AppTheme.positiveText(context),
            text: l10n.profileStrength(PlayerProfileCard.axisGoal(strong, l10n)),
          ),
        if (profile.strongest != null && profile.weakest != null) const SizedBox(height: 4),
        if (profile.weakest case final weak?)
          _Highlight(
            icon: Icons.trending_down,
            color: AppTheme.negativeText(context),
            text: l10n.profileWeakness(PlayerProfileCard.axisGoal(weak, l10n)),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 640) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 5, child: chart),
                  const SizedBox(width: 24),
                  Expanded(flex: 4, child: details),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: chart)),
                const SizedBox(height: 16),
                details,
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Text('${l10n.profileGames(profile.games)} · ${l10n.profileTapHint}',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
        if ((viewModel.level, viewModel.levelRating, timeClass) case (final base?, final rating?, final timeClass?))
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              () {
                const width = BlunderStatsViewModel.levelWidth;
                // En milieu de phrase : « en blitz ».
                final cadence =
                    (timeClass == 'daily' ? l10n.recapTimeClassDaily : FilterLabels.timeClass(timeClass, l10n))
                        .toLowerCase();
                return level != null
                    ? l10n.profileLevelBase(base.players, base.games, rating - width, rating + width, rating, cadence)
                    : l10n.profileLevelTooFew(
                        base.players, BlunderStatsViewModel.minLevelPlayers, rating - width, rating + width, cadence);
              }(),
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

class _Radar extends StatelessWidget {
  final PlayerProfile profile;

  /// Moyenne des joueurs du même niveau ; null si inconnue.
  final ProfileScores? level;

  const _Radar({required this.profile, this.level});

  /// Marges autour du diagramme, pour les titres des branches.
  static const EdgeInsets _padding = EdgeInsets.symmetric(horizontal: 44, vertical: 14);

  /// Trait des adversaires, un peu estompé pour laisser ressortir le joueur.
  static Color opponentColor(ColorScheme scheme) => scheme.onSurfaceVariant.withValues(alpha: 0.8);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const min = PlayerProfileCard.chartMin;
    // Points dessinés à part (voir [dots]) : aucun sur une branche sans note.
    List<RadarEntry> entries(ProfileScores scores) => [
          for (final value in PlayerProfileService.chartPolygon([for (final axis in ProfileAxis.values) scores[axis]]))
            RadarEntry(value: value),
        ];
    // Jeux invisibles qui fixent l'échelle de 0 (centre) à 100.
    RadarDataSet bound(double value) => RadarDataSet(
          dataEntries: [for (final _ in ProfileAxis.values) RadarEntry(value: value)],
          fillColor: Colors.transparent,
          borderColor: Colors.transparent,
          borderWidth: 0,
          entryRadius: 0,
        );
    final radar = RadarChart(
      RadarChartData(
        radarShape: RadarShape.polygon,
        isMinValueAtCenter: true,
        tickCount: 3,
        ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 1),
        tickBorderData: BorderSide(color: scheme.outlineVariant),
        gridBorderData: BorderSide(color: scheme.outlineVariant),
        radarBorderData: BorderSide(color: scheme.outline),
        radarTouchData: RadarTouchData(enabled: false),
        dataSets: [
          bound(min),
          bound(100),
          RadarDataSet(
            dataEntries: entries(profile.opponents),
            fillColor: Colors.transparent,
            borderColor: opponentColor(scheme),
            borderWidth: 1.5,
            entryRadius: 0,
          ),
          if (level case final level?)
            RadarDataSet(
              dataEntries: entries(level),
              fillColor: Colors.transparent,
              borderColor: AppTheme.levelLine(context),
              borderWidth: 2,
              entryRadius: 0,
            ),
          RadarDataSet(
            dataEntries: entries(profile.player),
            fillColor: scheme.primary.withValues(alpha: 0.25),
            borderColor: scheme.primary,
            borderWidth: 2.5,
            entryRadius: 0,
          ),
        ],
      ),
      // Sans animation, pour que le tracé reste aligné sur les points (voir dots).
      duration: Duration.zero,
    );
    final number = NumberFormat('0', Localizations.localeOf(context).toString());
    final tickStyle = theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant);
    final titleStyle = theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface);
    final axisCount = ProfileAxis.values.length;
    return Semantics(
      label: l10n.profileChartLabel,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final center = Offset(size.width / 2, size.height / 2);
          // Même géométrie que fl_chart : 80 % de la plus petite demi-dimension.
          final radius =
              math.min(size.width - _padding.horizontal, size.height - _padding.vertical) / 2 * 0.8;
          Offset at(double angle, double distance) =>
              center + Offset(math.cos(angle), math.sin(angle)) * distance;
          // Élément centré sur [point].
          Widget place(Offset point, Widget child) => Positioned(
                left: point.dx,
                top: point.dy,
                child: FractionalTranslation(translation: const Offset(-0.5, -0.5), child: child),
              );
          final step = 2 * math.pi / axisCount;
          // Valeurs des cercles, au milieu du côté entre les deux premières branches.
          final tickAngle = -math.pi / 2 + step / 2;
          final ticks = [...PlayerProfileService.chartTicks, 100];
          // Points des branches notées de [scores].
          Iterable<Widget> dots(ProfileScores scores, Color color, double size) => [
                for (final axis in ProfileAxis.values)
                  if (scores[axis] != null)
                    place(
                      at(-math.pi / 2 + step * axis.index,
                          radius * PlayerProfileService.chartValue(scores[axis]!) / 100),
                      IgnorePointer(
                        child: Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                        ),
                      ),
                    ),
              ];
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: Padding(padding: _padding, child: radar)),
              ...dots(profile.opponents, opponentColor(scheme), 4),
              if (level case final level?) ...dots(level, AppTheme.levelLine(context), 5),
              ...dots(profile.player, scheme.primary, 6),
              for (final tick in ticks)
                place(
                  at(tickAngle, radius * PlayerProfileService.chartValue(tick.toDouble()) / 100 * math.cos(step / 2) - 9),
                  ExcludeSemantics(child: Text(number.format(tick), style: tickStyle)),
                ),
              for (final axis in ProfileAxis.values)
                place(
                  at(-math.pi / 2 + step * axis.index, radius * 1.18 + 8),
                  _AxisTitle(
                    label: PlayerProfileCard.axisLabel(axis, l10n),
                    // Estompé quand le joueur n'a pas de note sur cette branche.
                    style: profile.player[axis] == null
                        ? titleStyle?.copyWith(color: scheme.onSurfaceVariant)
                        : titleStyle,
                    onTap: () => showAxisExplanation(context, profile, axis, level: level),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Titre d'une branche du diagramme : le toucher explique son calcul.
class _AxisTitle extends StatelessWidget {
  final String label;
  final TextStyle? style;
  final VoidCallback onTap;

  const _AxisTitle({required this.label, required this.style, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: style),
                const SizedBox(width: 3),
                Icon(Icons.info_outline, size: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      );
}

/// Point fort ou point à travailler, en vert ou en rouge avec une icône.
class _Highlight extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _Highlight({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      );
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 14, height: 4, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      );
}

/// Notes du joueur et de ses adversaires, branche par branche ; toucher
/// une ligne explique son calcul ([showAxisExplanation]).
class _ScoreTable extends StatelessWidget {
  final PlayerProfile profile;

  /// Moyenne des joueurs du même niveau (troisième colonne) ; null si
  /// inconnue.
  final ProfileScores? level;

  const _ScoreTable({required this.profile, this.level});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final number = NumberFormat('0', Localizations.localeOf(context).toString());
    String format(double? value) => value == null ? '—' : number.format(value);
    final header = theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant);
    final body = theme.textTheme.bodyMedium;
    final strong = body?.copyWith(fontWeight: FontWeight.bold, color: scheme.primary);
    // Colonnes plus étroites avec la troisième, pour tenir sur mobile.
    final scoreWidth = level == null ? 88.0 : 76.0;
    Widget score(String text, TextStyle? style) =>
        SizedBox(width: scoreWidth, child: Text(text, style: style, textAlign: TextAlign.end));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            const Spacer(),
            score(l10n.profileYou, header),
            score(l10n.profileOpponentsShort, header),
            if (level != null) score(l10n.profileLevelShort, header),
          ]),
        ),
        for (final axis in ProfileAxis.values) ...[
          if (axis == ProfileAxis.opening || axis == ProfileAxis.conversion)
            Padding(
              padding: EdgeInsets.fromLTRB(4, axis == ProfileAxis.opening ? 0 : 10, 4, 2),
              child: Text(
                axis == ProfileAxis.opening ? l10n.profileGroupAccuracy : l10n.profileGroupMoments,
                style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
              ),
            ),
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => showAxisExplanation(context, profile, axis, level: level),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Row(children: [
                Expanded(
                  child: Row(children: [
                    Flexible(child: Text(PlayerProfileCard.axisLabel(axis, l10n), style: body)),
                    const SizedBox(width: 6),
                    Icon(Icons.info_outline, size: 16, color: scheme.onSurfaceVariant),
                  ]),
                ),
                score(format(profile.player[axis]), strong),
                score(format(profile.opponents[axis]), body),
                if (level case final level?) score(format(level[axis]), body),
              ]),
            ),
          ),
        ],
      ],
    );
  }
}

/// Fenêtre « comment c'est calculé » de la branche [axis], avec les notes
/// (et celle des joueurs du même niveau [level], si connue).
Future<void> showAxisExplanation(BuildContext context, PlayerProfile profile, ProfileAxis axis,
    {ProfileScores? level}) {
  final l10n = AppLocalizations.of(context)!;
  final number = NumberFormat('0', Localizations.localeOf(context).toString());
  String format(double? value) => value == null ? '—' : number.format(value);
  String blunderRate(ProfileScores scores) => scores.blunders == 0
      ? l10n.profileBlunderNone
      : l10n.profileBlunderEvery(number.format(scores.playedMoves / scores.blunders));
  final minMoves = l10n.profileHowMinMoves(PlayerProfileService.minPhaseMoves);
  // Propre à la branche ; d'où viennent les chiffres et la comparaison avec
  // les adversaires, communs à plusieurs branches, suivent en italique.
  final paragraphs = switch (axis) {
    ProfileAxis.opening => [l10n.profileHowOpening, minMoves],
    ProfileAxis.middlegame => [l10n.profileHowMiddlegame, minMoves],
    ProfileAxis.endgame => [l10n.profileHowEndgame, minMoves],
    ProfileAxis.conversion => [l10n.profileHowConversion(PlayerProfileService.minMomentGames)],
    ProfileAxis.defense => [l10n.profileHowDefense(PlayerProfileService.minMomentGames)],
    ProfileAxis.tactics => [l10n.profileHowTactics(PlayerProfileService.minChances)],
    ProfileAxis.blunderFree => [l10n.profileHowBlunderFree(PlayerProfileService.minMomentGames)],
    ProfileAxis.time => [l10n.profileHowTime],
  };
  final source = switch (axis) {
    ProfileAxis.conversion ||
    ProfileAxis.defense ||
    ProfileAxis.tactics ||
    ProfileAxis.blunderFree =>
      l10n.profileHowWinChances,
    _ => l10n.profileHowAccuracy,
  };
  return showDialog<void>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      final body = theme.textTheme.bodyMedium;
      final common = body?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontStyle: FontStyle.italic);
      return AlertDialog(
        title: Text(PlayerProfileCard.axisLabel(axis, l10n)),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.profileAxisScores(format(profile.player[axis]), format(profile.opponents[axis])),
                  style: theme.textTheme.titleMedium,
                ),
                if (level != null)
                  Text(
                    l10n.profileAxisLevel(format(level[axis])),
                    style: theme.textTheme.titleSmall?.copyWith(color: AppTheme.levelLine(context)),
                  ),
                if (axis == ProfileAxis.blunderFree) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.profileBlunderRates(blunderRate(profile.player), blunderRate(profile.opponents)),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ] else if (!PlayerProfileCard.isPhase(axis) && axis != ProfileAxis.time) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.profileAxisCases(profile.player.moves[axis] ?? 0, profile.opponents.moves[axis] ?? 0),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: 12),
                for (final paragraph in paragraphs)
                  Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(paragraph, style: body)),
                const Divider(height: 16),
                for (final paragraph in [
                  source,
                  l10n.profileScale,
                  l10n.profileHowOpponents,
                  if (level != null)
                    l10n.profileHowLevel(BlunderStatsViewModel.levelWidth, BlunderStatsViewModel.gameCount),
                ])
                  Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(paragraph, style: common)),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).closeButtonLabel),
          ),
        ],
      );
    },
  );
}
