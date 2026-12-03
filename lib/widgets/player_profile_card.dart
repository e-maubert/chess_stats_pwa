import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../services/player_profile_service.dart';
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
    final opponentColor = scheme.onSurfaceVariant;
    final chart = AspectRatio(
      aspectRatio: 1.25,
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 44), child: _Radar(profile: profile)),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            _Legend(color: playerColor, label: l10n.profileYou),
            _Legend(color: opponentColor, label: l10n.profileOpponents),
          ],
        ),
        const SizedBox(height: 12),
        _ScoreTable(profile: profile),
        if (profile.strongest != null || profile.weakest != null) const SizedBox(height: 12),
        if (profile.strongest case final strong?)
          Text(l10n.profileStrength(PlayerProfileCard.axisLabel(strong, l10n)), style: theme.textTheme.bodyLarge),
        if (profile.weakest case final weak?)
          Text(l10n.profileWeakness(PlayerProfileCard.axisLabel(weak, l10n)), style: theme.textTheme.bodyLarge),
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
      ],
    );
  }
}

class _Radar extends StatelessWidget {
  final PlayerProfile profile;

  const _Radar({required this.profile});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const min = PlayerProfileCard.chartMin;
    List<RadarEntry> entries(ProfileScores scores) => [
          for (final axis in ProfileAxis.values)
            RadarEntry(value: scores[axis] == null ? min : PlayerProfileService.chartValue(axis, scores[axis]!)),
        ];
    // Jeux invisibles qui fixent l'échelle de 0 (centre) à 100.
    RadarDataSet bound(double value) => RadarDataSet(
          dataEntries: [for (final _ in ProfileAxis.values) RadarEntry(value: value)],
          fillColor: Colors.transparent,
          borderColor: Colors.transparent,
          borderWidth: 0,
          entryRadius: 0,
        );
    return Semantics(
      label: l10n.profileChartLabel,
      child: RadarChart(
        RadarChartData(
          radarShape: RadarShape.polygon,
          isMinValueAtCenter: true,
          tickCount: 3,
          ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 1),
          tickBorderData: BorderSide(color: scheme.outlineVariant),
          gridBorderData: BorderSide(color: scheme.outlineVariant),
          radarBorderData: BorderSide(color: scheme.outline),
          titlePositionPercentageOffset: 0.18,
          titleTextStyle: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurface),
          getTitle: (index, angle) => RadarChartTitle(text: PlayerProfileCard.axisLabel(ProfileAxis.values[index], l10n)),
          radarTouchData: RadarTouchData(enabled: false),
          dataSets: [
            bound(min),
            bound(100),
            RadarDataSet(
              dataEntries: entries(profile.opponents),
              fillColor: scheme.onSurfaceVariant.withValues(alpha: 0.12),
              borderColor: scheme.onSurfaceVariant,
              borderWidth: 1.5,
              entryRadius: 2,
            ),
            RadarDataSet(
              dataEntries: entries(profile.player),
              fillColor: scheme.primary.withValues(alpha: 0.25),
              borderColor: scheme.primary,
              borderWidth: 2.5,
              entryRadius: 3,
            ),
          ],
        ),
      ),
    );
  }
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

  const _ScoreTable({required this.profile});

  static const double _scoreWidth = 88;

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
    Widget score(String text, TextStyle? style) =>
        SizedBox(width: _scoreWidth, child: Text(text, style: style, textAlign: TextAlign.end));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(children: [
            const Spacer(),
            score(l10n.profileYou, header),
            score(l10n.profileOpponentsShort, header),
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
            onTap: () => showAxisExplanation(context, profile, axis),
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
              ]),
            ),
          ),
        ],
      ],
    );
  }
}

/// Fenêtre « comment c'est calculé » de la branche [axis], avec les notes.
Future<void> showAxisExplanation(BuildContext context, PlayerProfile profile, ProfileAxis axis) {
  final l10n = AppLocalizations.of(context)!;
  final number = NumberFormat('0', Localizations.localeOf(context).toString());
  String format(double? value) => value == null ? '—' : number.format(value);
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
                if (!PlayerProfileCard.isPhase(axis) && axis != ProfileAxis.time) ...[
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
                  PlayerProfileCard.isPhase(axis) ? l10n.profileScalePhases : l10n.profileScaleMoments,
                  l10n.profileHowOpponents,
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
