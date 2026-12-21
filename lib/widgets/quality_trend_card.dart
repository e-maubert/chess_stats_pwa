import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/country_game.dart';
import '../services/eval_store.dart';
import '../services/game_repository.dart';
import '../services/position_evaluator.dart';
import '../services/quality_trend_service.dart';
import '../services/shared_eval_store.dart';
import '../theme/app_theme.dart';
import '../viewmodels/player_games_viewmodel.dart';
import '../viewmodels/quality_trend_viewmodel.dart';
import '../viewmodels/stats_filter_viewmodel.dart';
import '../viewmodels/stats_period_viewmodel.dart';
import 'stats_filter_selectors.dart';
import 'visibility_trigger.dart';

/// Carte « Évolution de ta qualité de jeu » : ta précision et celle de tes
/// adversaires semaine par semaine, et leur classement moyen, pour savoir
/// si c'est toi qui joues moins bien ou eux qui jouent mieux.
class QualityTrendCard extends StatelessWidget {
  /// Parties de la période.
  final List<CountryGame> games;

  const QualityTrendCard({super.key, required this.games});

  @override
  Widget build(BuildContext context) {
    final players = context.read<PlayerGamesViewModel>();
    final repository = context.read<GameRepository>();
    final weekCount = QualityTrendService.weekCount(context.watch<StatsPeriodViewModel>().period.days);
    return ChangeNotifierProvider(
      key: ObjectKey((games, weekCount)),
      create: (context) => QualityTrendViewModel(
        games,
        weekCount: weekCount,
        username: players.username,
        repository: repository,
        store: context.read<EvalStore>(),
        shared: context.read<SharedEvalStore?>(),
        book: context.read<PositionEvaluator>(),
        timeClassFilter: context.read<TimeClassViewModel>(),
        colorFilter: context.read<PlayerColorViewModel>(),
        openingFilter: context.read<OpeningFilterViewModel>(),
      ),
      child: Consumer<QualityTrendViewModel>(builder: _content),
    );
  }

  Widget _content(BuildContext context, QualityTrendViewModel viewModel, Widget? child) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final timeClass = viewModel.trendTimeClass;
    final weeks = viewModel.weeks;
    final hasData = weeks.any((week) => week.games > 0);
    final pending = viewModel.pending.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Titre et cadence affichée : la précision ne se compare que dans
        // une même cadence.
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(
            spacing: 10,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(l10n.qualityTrendTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              if (timeClass != null) _timeClassBadge(context, timeClass, l10n),
            ],
          ),
        ),
        if (timeClass == null)
          Text(l10n.qualityTrendNoGames, style: muted)
        else ...[
          Text(l10n.qualityTrendIntro(viewModel.weekCount, QualityTrendService.perWeek), style: muted),
          if (viewModel.timeClass == null) ...[
            const SizedBox(height: 4),
            Text(l10n.qualityTrendMainTimeClass(_cadence(timeClass, l10n)), style: muted),
          ],
          VisibilityTrigger(onVisible: viewModel.load),
          const SizedBox(height: 16),
          if (hasData) ...[
            _tiles(context, weeks, l10n),
            const SizedBox(height: 12),
            _verdict(context, viewModel.verdict, l10n),
            const SizedBox(height: 16),
            _legend(context, l10n),
            const SizedBox(height: 8),
            // Marge à droite : le point de la dernière semaine en entier.
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(height: 200, child: _accuracyChart(context, weeks, l10n)),
            ),
            const SizedBox(height: 12),
            Text(l10n.qualityTrendRatingTitle, style: muted),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: SizedBox(height: 90, child: _ratingChart(context, weeks)),
            ),
            const SizedBox(height: 12),
            Text(l10n.qualityTrendGames(viewModel.analysedGames, viewModel.reusedGames), style: muted),
          ] else if (viewModel.loading)
            Text(l10n.qualityTrendLoading, style: muted),
          if (viewModel.running)
            _progress(context, viewModel, l10n)
          else if (viewModel.failed) ...[
            const SizedBox(height: 12),
            Text(l10n.moveQualityError,
                style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.negativeText(context))),
            TextButton(onPressed: viewModel.start, child: Text(l10n.retry)),
          ] else if (!viewModel.loading && pending > 0)
            _button(viewModel.start, Icons.play_arrow, l10n.qualityTrendAnalyse(pending))
          else if (!viewModel.loading && viewModel.nextBatch > 0)
            _button(viewModel.more, Icons.add, l10n.moveQualityMore(viewModel.nextBatch)),
        ],
      ],
    );
  }

  /// Pastille de la cadence affichée, à sa couleur.
  static Widget _timeClassBadge(BuildContext context, String timeClass, AppLocalizations l10n) {
    final color = AppTheme.timeClassColor(context, timeClass);
    final label = timeClass == 'daily' ? l10n.recapTimeClassDaily : FilterLabels.timeClass(timeClass, l10n);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: color, fontWeight: FontWeight.bold)),
    );
  }

  /// Cadence en minuscules, en milieu de phrase (« en blitz »).
  static String _cadence(String timeClass, AppLocalizations l10n) =>
      (timeClass == 'daily' ? l10n.recapTimeClassDaily : FilterLabels.timeClass(timeClass, l10n)).toLowerCase();

  static Color _playerColor(BuildContext context) => Theme.of(context).colorScheme.primary;
  static Color _opponentColor(BuildContext context) => AppTheme.opponentLine(Theme.of(context).colorScheme);

  /// Début → fin de la période pour la précision du joueur, celle de ses
  /// adversaires et leur classement.
  Widget _tiles(BuildContext context, List<TrendWeek> weeks, AppLocalizations l10n) {
    final locale = Localizations.localeOf(context).toString();
    final decimal = NumberFormat('0.0', locale);
    final integer = NumberFormat('0', locale);
    // Écart vu du joueur : sa précision qui monte est une bonne nouvelle,
    // celle de ses adversaires une moins bonne.
    Widget tile(String label, ({double from, double to})? edges, NumberFormat format, double threshold,
        {bool? higherIsBetter}) {
      final theme = Theme.of(context);
      final value = theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold);
      String delta = l10n.qualityTrendNoTrend;
      Color? color;
      if (edges != null) {
        final change = edges.to - edges.from;
        if (change.abs() >= threshold) {
          delta = '${change > 0 ? '+' : '−'}${format.format(change.abs())}';
          if (higherIsBetter != null) {
            color = (change > 0) == higherIsBetter ? AppTheme.positiveText(context) : AppTheme.negativeText(context);
          }
        } else {
          delta = l10n.qualityTrendStable;
        }
      }
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  maxLines: 2),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: edges == null
                    ? Text('–', style: value)
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(format.format(edges.from), style: value),
                          // Flèche dessinée : la police n'a pas le caractère.
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(Icons.arrow_forward, size: 16, color: theme.colorScheme.onSurfaceVariant),
                          ),
                          Text(format.format(edges.to), style: value),
                        ],
                      ),
              ),
              Text(delta,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: color ?? theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        tile(l10n.qualityTrendYourAccuracy, QualityTrendService.edges(weeks, (week) => week.player), decimal,
            QualityTrendService.threshold,
            higherIsBetter: true),
        const SizedBox(width: 8),
        tile(l10n.qualityTrendOpponentAccuracy, QualityTrendService.edges(weeks, (week) => week.opponent), decimal,
            QualityTrendService.threshold,
            higherIsBetter: false),
        const SizedBox(width: 8),
        tile(l10n.qualityTrendOpponentRating, QualityTrendService.edges(weeks, (week) => week.opponentRating),
            integer, QualityTrendService.ratingThreshold),
      ],
    );
  }

  /// Conclusion en deux phrases : le jeu du joueur, puis celui de ses
  /// adversaires rapporté à leur classement (à classement plus bas, jouer
  /// aussi bien, c'est être plus fort).
  Widget _verdict(BuildContext context, TrendVerdict? verdict, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final String text;
    String? detail;
    if (verdict == null) {
      text = l10n.qualityTrendVerdictUnknown(QualityTrendService.minWeeks);
    } else {
      text = switch (verdict.player) {
        Trend.down => l10n.qualityTrendPlayerDown,
        Trend.stable => l10n.qualityTrendPlayerStable,
        Trend.up => l10n.qualityTrendPlayerUp,
      };
      detail = switch ((verdict.opponents, verdict.rating)) {
        (Trend.up, Trend.up) => l10n.qualityTrendOpponentsUpRatingUp,
        (Trend.up, Trend.stable) => l10n.qualityTrendOpponentsUpRatingStable,
        (Trend.up, Trend.down) => l10n.qualityTrendOpponentsUpRatingDown,
        (Trend.stable, Trend.up) => l10n.qualityTrendOpponentsStableRatingUp,
        (Trend.stable, Trend.stable) => l10n.qualityTrendOpponentsStableRatingStable,
        (Trend.stable, Trend.down) => l10n.qualityTrendOpponentsStableRatingDown,
        (Trend.down, Trend.up) => l10n.qualityTrendOpponentsDownRatingUp,
        (Trend.down, Trend.stable) => l10n.qualityTrendOpponentsDownRatingStable,
        (Trend.down, Trend.down) => l10n.qualityTrendOpponentsDownRatingDown,
      };
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(verdict == null ? Icons.info_outline : Icons.lightbulb_outline,
            size: 18, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
              if (detail != null) ...[
                const SizedBox(height: 2),
                Text(detail,
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _legend(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    Widget line(Color color, {bool dashed = false}) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < (dashed ? 3 : 1); i++) ...[
              if (i > 0) const SizedBox(width: 3),
              Container(width: dashed ? 4 : 18, height: 3, color: color),
            ],
          ],
        );
    Widget item(Widget mark, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [mark, const SizedBox(width: 6), Text(label, style: style)],
        );
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        item(line(_playerColor(context)), l10n.qualityTrendYou),
        item(line(_opponentColor(context), dashed: true), l10n.qualityTrendOpponents),
        item(
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: theme.colorScheme.onSurfaceVariant, width: 2),
            ),
          ),
          l10n.qualityTrendFewGames(QualityTrendService.perWeek),
        ),
      ],
    );
  }

  /// Point d'une semaine : creux si elle a moins de
  /// [QualityTrendService.perWeek] parties.
  static FlDotData _dots(BuildContext context, List<TrendWeek> weeks, Color color) => FlDotData(
        getDotPainter: (spot, percent, bar, index) {
          final few = weeks[spot.x.toInt()].games < QualityTrendService.perWeek;
          return FlDotCirclePainter(
            radius: 3.5,
            color: few ? Theme.of(context).colorScheme.surface : color,
            strokeColor: color,
            strokeWidth: 2,
          );
        },
      );

  static List<FlSpot> _spots(List<TrendWeek> weeks, double? Function(TrendWeek week) value) => [
        for (final (index, week) in weeks.indexed)
          if (value(week) case final y?) FlSpot(index.toDouble(), y) else FlSpot.nullSpot,
      ];

  /// Bornes arrondies de l'axe vertical autour de [values], au moins
  /// [span] de haut.
  static ({double min, double max}) _range(Iterable<double> values, double step, double span) {
    var low = values.reduce((a, b) => a < b ? a : b), high = values.reduce((a, b) => a > b ? a : b);
    if (high - low < span) {
      final middle = (low + high) / 2;
      low = middle - span / 2;
      high = middle + span / 2;
    }
    return (min: (low / step).floor() * step, max: (high / step).ceil() * step);
  }

  Widget _accuracyChart(BuildContext context, List<TrendWeek> weeks, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final player = _playerColor(context), opponent = _opponentColor(context);
    final values = <double>[
      for (final week in weeks) ...[week.player, week.opponent].whereType<double>()
    ];
    final range = _range(values, 2, 6);
    final day = DateFormat.Md(Localizations.localeOf(context).toString());
    final number = NumberFormat('0.0', Localizations.localeOf(context).toString());
    final labelStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant, fontSize: 11);
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (weeks.length - 1).toDouble(),
        minY: range.min,
        maxY: range.max,
        gridData: FlGridData(drawVerticalLine: false, horizontalInterval: 2),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 2,
              getTitlesWidget: (value, meta) =>
                  SideTitleWidget(meta: meta, child: Text(value.toInt().toString(), style: labelStyle)),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              // Une date par semaine sur 1 mois, une sur trois sur 3 mois.
              interval: weeks.length <= 6 ? 1 : 3,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                child: Text(day.format(weeks[value.toInt()].start), style: labelStyle),
              ),
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => theme.colorScheme.inverseSurface,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (spots) => [
              for (final (index, spot) in spots.indexed)
                LineTooltipItem(
                  '${index == 0 ? '${l10n.qualityTrendWeek(day.format(weeks[spot.x.toInt()].start), weeks[spot.x.toInt()].games)}\n' : ''}'
                  '${spot.barIndex == 0 ? l10n.qualityTrendYou : l10n.qualityTrendOpponents} ${number.format(spot.y)}',
                  TextStyle(color: theme.colorScheme.onInverseSurface, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: _spots(weeks, (week) => week.player),
            color: player,
            barWidth: 2.5,
            isCurved: true,
            preventCurveOverShooting: true,
            dotData: _dots(context, weeks, player),
          ),
          LineChartBarData(
            spots: _spots(weeks, (week) => week.opponent),
            color: opponent,
            barWidth: 2.5,
            isCurved: true,
            preventCurveOverShooting: true,
            dashArray: [5, 4],
            dotData: _dots(context, weeks, opponent),
          ),
        ],
      ),
    );
  }

  Widget _ratingChart(BuildContext context, List<TrendWeek> weeks) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final values = [for (final week in weeks) week.opponentRating].whereType<double>();
    var range = _range(values, 50, 100);
    // Graduations espacées sur ce petit graphique : tous les 100 points si
    // l'écart est grand.
    final step = range.max - range.min > 200 ? 100.0 : 50.0;
    range = _range(values, step, 100);
    final labelStyle = theme.textTheme.bodySmall?.copyWith(color: color, fontSize: 11);
    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (weeks.length - 1).toDouble(),
        minY: range.min,
        maxY: range.max,
        gridData: FlGridData(drawVerticalLine: false, horizontalInterval: step),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: step,
              getTitlesWidget: (value, meta) =>
                  SideTitleWidget(meta: meta, child: Text(value.toInt().toString(), style: labelStyle)),
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => theme.colorScheme.inverseSurface,
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  spot.y.round().toString(),
                  TextStyle(color: theme.colorScheme.onInverseSurface, fontWeight: FontWeight.bold),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: _spots(weeks, (week) => week.opponentRating),
            color: color,
            barWidth: 2,
            isCurved: true,
            preventCurveOverShooting: true,
            // Petits points : une semaine isolée reste visible.
            dotData: FlDotData(
              getDotPainter: (spot, percent, bar, index) =>
                  FlDotCirclePainter(radius: 2.5, color: color, strokeWidth: 0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _button(VoidCallback onPressed, IconData icon, String label) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Center(child: FilledButton.tonalIcon(onPressed: onPressed, icon: Icon(icon), label: Text(label))),
      );

  Widget _progress(BuildContext context, QualityTrendViewModel viewModel, AppLocalizations l10n) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: ValueListenableBuilder<double>(
          valueListenable: viewModel.progress,
          builder: (context, value, child) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(value: value > 0 ? value : null),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.moveQualityProgress(
                        viewModel.currentGame == 0 ? 1 : viewModel.currentGame,
                        viewModel.pendingCount,
                        '${(value * 100).round()}%',
                      ),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: viewModel.stop,
                    icon: const Icon(Icons.stop),
                    label: Text(l10n.moveQualityStop),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
}
