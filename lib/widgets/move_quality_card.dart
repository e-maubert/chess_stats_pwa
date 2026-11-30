import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country_game.dart';
import '../models/move_quality.dart';
import '../services/eval_store.dart';
import '../services/game_repository.dart';
import '../services/position_evaluator.dart';
import '../theme/app_theme.dart';
import '../viewmodels/move_quality_viewmodel.dart';
import '../viewmodels/player_games_viewmodel.dart';
import '../viewmodels/stats_filter_viewmodel.dart';

/// Qualité des coups du joueur sur ses dernières parties (selon les
/// filtres) : anneau par qualité (Génial, Parfait… Gaffe) et légende.
/// L'analyse, longue, se lance avec un bouton.
class MoveQualityCard extends StatelessWidget {
  final List<CountryGame> games;

  const MoveQualityCard({super.key, required this.games});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      key: ObjectKey(games),
      create: (context) => MoveQualityViewModel(
        games,
        username: context.read<PlayerGamesViewModel>().username,
        repository: context.read<GameRepository>(),
        store: context.read<EvalStore>(),
        book: context.read<PositionEvaluator>(),
        timeClassFilter: context.read<TimeClassViewModel>(),
        colorFilter: context.read<PlayerColorViewModel>(),
        openingFilter: context.read<OpeningFilterViewModel>(),
      ),
      child: Consumer<MoveQualityViewModel>(builder: _content),
    );
  }

  Widget _content(BuildContext context, MoveQualityViewModel viewModel, Widget? child) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final targets = viewModel.targets;
    final counts = viewModel.counts;
    final times = viewModel.gameTimes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(l10n.moveQualityTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        ),
        Text(l10n.moveQualityIntro(MoveQualityViewModel.batchSize), style: muted),
        const SizedBox(height: 16),
        if (targets.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text(l10n.moveQualityNoGames)),
          )
        else ...[
          // Analyse lancée dès que la carte apparaît à l'écran.
          _VisibilityTrigger(onVisible: viewModel.startIfNew),
          if (counts.total > 0) ...[
            _ring(context, counts, l10n),
            const SizedBox(height: 12),
            Text(l10n.moveQualityGames(viewModel.analysedGames, targets.length), style: muted),
          ],
          if (viewModel.running)
            _progress(context, viewModel, l10n)
          else if (viewModel.failed) ...[
            const SizedBox(height: 12),
            Text(l10n.moveQualityError, style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.negativeText(context))),
            TextButton(onPressed: viewModel.start, child: Text(l10n.retry)),
          ] else if (!viewModel.complete && viewModel.stopped)
            _button(viewModel.start, Icons.play_arrow, l10n.moveQualityResume)
          else if (viewModel.complete && viewModel.nextBatch > 0)
            _button(viewModel.more, Icons.add, l10n.moveQualityMore(viewModel.nextBatch)),
          if (times.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              l10n.moveQualityTiming(
                times.length,
                _seconds(times.fold(Duration.zero, (a, b) => a + b)),
                _seconds(times.fold(Duration.zero, (a, b) => a + b) ~/ times.length),
              ),
              style: muted,
            ),
          ],
        ],
        const SizedBox(height: 8),
        Text(l10n.moveQualitySource, style: muted),
      ],
    );
  }

  Widget _button(VoidCallback onPressed, IconData icon, String label) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Center(
          child: FilledButton.tonalIcon(onPressed: onPressed, icon: Icon(icon), label: Text(label)),
        ),
      );

  static String _seconds(Duration duration) => (duration.inMilliseconds / 1000).toStringAsFixed(1);

  Widget _progress(BuildContext context, MoveQualityViewModel viewModel, AppLocalizations l10n) => Padding(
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

  /// Anneau (total au centre) et légende : à côté sur grand écran, dessous
  /// sur mobile.
  Widget _ring(BuildContext context, MoveQualityCounts counts, AppLocalizations l10n) {
    final textTheme = Theme.of(context).textTheme;
    final total = counts.total;
    final present = [
      for (final quality in MoveQuality.values)
        if (counts[quality] > 0) quality
    ];
    final ring = SizedBox(
      width: 180,
      height: 180,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 1.5,
              centerSpaceRadius: 58,
              startDegreeOffset: -90,
              sections: [
                for (final quality in present)
                  PieChartSectionData(
                    value: counts[quality].toDouble(),
                    color: AppTheme.moveQualityColor(quality),
                    radius: 28,
                    showTitle: false,
                  ),
              ],
            ),
          ),
          ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$total', style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                Text(l10n.moveQualityMoves(total), style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
    final legend = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final quality in present)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: AppTheme.moveQualityColor(quality), shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                SizedBox(width: 130, child: Text(label(quality, l10n), style: textTheme.bodyMedium)),
                SizedBox(
                  width: 36,
                  child: Text('${counts[quality]}',
                      textAlign: TextAlign.right, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                ),
                SizedBox(
                  width: 48,
                  child: Text('${(counts[quality] * 100 / total).toStringAsFixed(1)}%',
                      textAlign: TextAlign.right, style: textTheme.bodySmall),
                ),
              ],
            ),
          ),
      ],
    );
    return Center(
      child: Wrap(
        spacing: 32,
        runSpacing: 16,
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [ring, legend],
      ),
    );
  }

  /// Nom affiché d'une qualité.
  static String label(MoveQuality quality, AppLocalizations l10n) => switch (quality) {
        MoveQuality.theory => l10n.moveQualityTheory,
        MoveQuality.genius => l10n.moveQualityGenius,
        MoveQuality.great => l10n.moveQualityGreat,
        MoveQuality.onlyMove => l10n.moveQualityOnlyMove,
        MoveQuality.perfect => l10n.moveQualityPerfect,
        MoveQuality.veryGood => l10n.moveQualityVeryGood,
        MoveQuality.decent => l10n.moveQualityDecent,
        MoveQuality.imprecise => l10n.moveQualityImprecise,
        MoveQuality.mistake => l10n.moveQualityMistake,
        MoveQuality.miss => l10n.moveQualityMiss,
        MoveQuality.blunder => l10n.moveQualityBlunder,
      };
}

/// Appelle [onVisible] la première fois que cet endroit de la page est à
/// l'écran (au premier affichage ou en faisant défiler la page).
class _VisibilityTrigger extends StatefulWidget {
  final VoidCallback onVisible;

  const _VisibilityTrigger({required this.onVisible});

  @override
  State<_VisibilityTrigger> createState() => _VisibilityTriggerState();
}

class _VisibilityTriggerState extends State<_VisibilityTrigger> {
  ScrollPosition? _position;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_done || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top >= 0 && top < MediaQuery.sizeOf(context).height) {
      _done = true;
      _position?.removeListener(_check);
      widget.onVisible();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
