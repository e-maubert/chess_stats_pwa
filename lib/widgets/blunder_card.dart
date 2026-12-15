import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/blunder.dart';
import '../models/country_game.dart';
import '../models/move_quality.dart';
import '../services/blunder_service.dart';
import '../services/blunder_stats_service.dart';
import '../services/eval_store.dart';
import '../services/game_repository.dart';
import '../services/game_storage_policy.dart';
import '../services/opening_improvement_service.dart';
import '../services/position_evaluator.dart';
import '../services/shared_eval_store.dart';
import '../theme/app_theme.dart';
import '../viewmodels/blunder_stats_viewmodel.dart';
import '../viewmodels/player_games_viewmodel.dart';
import 'chess_board_view.dart';
import 'stats_filter_selectors.dart';

/// Couleurs des flèches (fixes, sur l'échiquier).
const Color _blunderArrow = AppTheme.boardMistakeArrow;
const Color _replyArrow = AppTheme.boardReplyArrow;
const Color _bestArrow = AppTheme.boardBestArrow;

/// Fournit à [child] l'analyse des parties de l'onglet « Axes
/// d'amélioration » ([BlunderStatsViewModel], cartes « Ton profil » et
/// « Tes gaffes ») et la lance. [games] : toutes les parties chargées ;
/// [timeClass], [color] et [opening] : filtres de la page (null = aucun).
class ImprovementAnalysisScope extends StatelessWidget {
  final List<CountryGame> games;
  final String? timeClass;
  final String? color;
  final String? opening;
  final Widget child;

  const ImprovementAnalysisScope({
    super.key,
    required this.games,
    this.timeClass,
    this.color,
    this.opening,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    // Clé stable : une mise à jour des parties en arrière-plan (nouvelle
    // liste, mêmes parties visées) ne relance pas l'analyse en cours ; un
    // changement de filtre (autres parties visées), si.
    final username = context.read<PlayerGamesViewModel>().username;
    final (analysed, targets) = BlunderStatsViewModel.select(
      games,
      context.read<GameRepository>().now,
      timeClass: timeClass,
      color: color,
      opening: opening,
    );
    return ChangeNotifierProvider(
      key: ValueKey('$username|$analysed|${targets.map(GameStoragePolicy.identity).join(',')}'),
      create: (context) => BlunderStatsViewModel(
        games,
        now: context.read<GameRepository>().now,
        username: username,
        repository: context.read<GameRepository>(),
        timeClassFilter: timeClass,
        colorFilter: color,
        openingFilter: opening,
        store: context.read<EvalStore>(),
        shared: context.read<SharedEvalStore?>(),
        book: context.read<PositionEvaluator>(),
      )..start(),
      child: child,
    );
  }
}

/// Carte « Tes gaffes » : ce que coûtent les gaffes du joueur, le motif de
/// la réponse de l'adversaire et le moment, avec un exemple sur
/// l'échiquier pour chaque catégorie (sous un [ImprovementAnalysisScope]).
class BlunderCard extends StatefulWidget {
  const BlunderCard({super.key});

  @override
  State<BlunderCard> createState() => _BlunderCardState();
}

/// Une ligne du bilan : ses gaffes, à montrer en exemple quand on la touche.
class _Group {
  final String id;
  final String label;
  final List<GameBlunder> blunders;

  const _Group(this.id, this.label, this.blunders);
}

class _BlunderCardState extends State<BlunderCard> {
  /// Ligne choisie ([_Group.id]) ; null = la première catégorie de coût.
  String? _selected;
  int _example = 0;

  void _select(String id) => setState(() {
        _selected = id;
        _example = 0;
      });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final viewModel = context.watch<BlunderStatsViewModel>();
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final timeClass = viewModel.timeClass;
    final stats = viewModel.stats;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.blundersTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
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
        Text(l10n.blundersIntro, style: muted),
        const SizedBox(height: 16),
        if (timeClass == null)
          Text(l10n.openingImprovementNoGames, style: muted)
        else if (viewModel.targets.isEmpty)
          Text(l10n.improvementNoFilteredGames, style: muted)
        else ...[
          if (viewModel.running) _progress(context, viewModel, l10n),
          if (viewModel.failed) ...[
            Text(l10n.moveQualityError,
                style: theme.textTheme.bodyMedium?.copyWith(color: AppTheme.negativeText(context))),
            TextButton(onPressed: viewModel.start, child: Text(l10n.retry)),
          ],
          if (stats.total == 0 && viewModel.complete && stats.games > 0)
            Text(l10n.blundersNone(stats.games), style: theme.textTheme.bodyLarge)
          else if (stats.total > 0)
            _summary(context, stats, l10n),
        ],
      ],
    );
  }

  Widget _progress(BuildContext context, BlunderStatsViewModel viewModel, AppLocalizations l10n) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: ValueListenableBuilder<double>(
          valueListenable: viewModel.progress,
          builder: (context, value, child) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(value: value > 0 ? value : null),
              const SizedBox(height: 8),
              Text(l10n.blundersLoading(viewModel.analysedGames, viewModel.targets.length),
                  style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      );

  Widget _summary(BuildContext context, BlunderStats stats, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final costs = [
      for (final (cost, blunders) in stats.byCost) _Group('cost:${cost.name}', costLabel(cost, l10n), blunders),
    ];
    final motifs = [
      for (final (motif, blunders) in stats.byMotif) _Group('motif:${motif.name}', motifLabel(motif, l10n), blunders),
    ];
    final pressure = stats.underTimePressure;
    final thrown = stats.thrownWins;
    final moments = [
      if (stats.timed > 0) _Group('pressure', l10n.blundersTimePressure, pressure),
      _Group('thrown', l10n.blundersThrownWins, thrown),
    ];
    final phases = [
      for (final MapEntry(key: phase, value: blunders) in stats.byPhase.entries)
        _Group('phase:${phase.name}', phaseLabel(phase, l10n), blunders),
    ];
    final all = [...costs, ...motifs, ...moments, ...phases];
    final selected = all.where((g) => g.id == _selected && g.blunders.isNotEmpty).firstOrNull ?? costs.first;
    final index = _example.clamp(0, selected.blunders.length - 1);

    Widget rows(List<_Group> groups, int total) => Column(
          children: [
            for (final group in groups)
              _CategoryRow(
                label: group.label,
                count: group.blunders.length,
                total: total,
                selected: group.id == selected.id,
                onTap: group.blunders.isEmpty ? null : () => _select(group.id),
              ),
          ],
        );

    final sections = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(l10n.blundersCostTitle),
        rows(costs, stats.total),
        const SizedBox(height: 16),
        _SectionTitle(l10n.blundersMotifTitle),
        if (motifs.isEmpty) Text(l10n.blundersNoMotif, style: muted) else rows(motifs, stats.total),
        const SizedBox(height: 16),
        _SectionTitle(l10n.blundersWhenTitle),
        for (final group in moments)
          _CategoryRow(
            label: group.label,
            count: group.blunders.length,
            total: group.id == 'pressure' ? stats.timed : stats.total,
            showTotal: true,
            selected: group.id == selected.id,
            onTap: group.blunders.isEmpty ? null : () => _select(group.id),
          ),
        const SizedBox(height: 8),
        Text(l10n.blundersByPhase, style: theme.textTheme.labelLarge),
        rows(phases, stats.total),
      ],
    );
    final example = _Example(
      title: l10n.blundersExampleTitle(selected.label),
      item: selected.blunders[index],
      index: index,
      count: selected.blunders.length,
      onPrevious: index > 0 ? () => setState(() => _example = index - 1) : null,
      onNext: index < selected.blunders.length - 1 ? () => setState(() => _example = index + 1) : null,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.blundersSummary(stats.total, stats.games),
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(l10n.blundersExampleHint, style: muted),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 700) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: sections),
                  const SizedBox(width: 24),
                  SizedBox(width: 320, child: example),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [sections, const SizedBox(height: 24), example],
            );
          },
        ),
      ],
    );
  }

  static String costLabel(BlunderCost cost, AppLocalizations l10n) => switch (cost) {
        BlunderCost.mateAllowed => l10n.blunderCostMateAllowed,
        BlunderCost.mateMissed => l10n.blunderCostMateMissed,
        BlunderCost.stalemate => l10n.blunderCostStalemate,
        BlunderCost.badTrade => l10n.blunderCostBadTrade,
        BlunderCost.queen => l10n.blunderCostQueen,
        BlunderCost.rook => l10n.blunderCostRook,
        BlunderCost.minorPiece => l10n.blunderCostMinorPiece,
        BlunderCost.promotionAllowed => l10n.blunderCostPromotionAllowed,
        BlunderCost.promotionMissed => l10n.blunderCostPromotionMissed,
        BlunderCost.other => l10n.blunderCostOther,
      };

  static String motifLabel(BlunderMotif motif, AppLocalizations l10n) => switch (motif) {
        BlunderMotif.hangingPiece => l10n.blunderMotifHangingPiece,
        BlunderMotif.fork => l10n.blunderMotifFork,
        BlunderMotif.backRankMate => l10n.blunderMotifBackRankMate,
      };

  static String phaseLabel(GamePhase phase, AppLocalizations l10n) => switch (phase) {
        GamePhase.opening => l10n.blundersPhaseOpening,
        GamePhase.middlegame => l10n.blundersPhaseMiddlegame,
        GamePhase.endgame => l10n.blundersPhaseEndgame,
      };
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
      );
}

/// Ligne d'une catégorie : nom, nombre de gaffes et barre ; touchée, elle
/// montre un exemple.
class _CategoryRow extends StatelessWidget {
  final String label;
  final int count;
  final int total;

  /// Affiche « 3 sur 9 » plutôt que « 3 ».
  final bool showTotal;
  final bool selected;
  final VoidCallback? onTap;

  const _CategoryRow({
    required this.label,
    required this.count,
    required this.total,
    this.showTotal = false,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: selected ? colors.primaryContainer.withValues(alpha: 0.6) : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
                  Text(
                    showTotal ? l10n.blundersOfTotal(count, total) : '$count',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : count / total,
                  minHeight: 6,
                  color: AppTheme.moveQualityGroupColor(MoveQualityGroup.blunder),
                  backgroundColor: colors.surfaceContainerHighest,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Exemple d'une catégorie : la position avant la gaffe, avec la gaffe, la
/// réponse de l'adversaire et le meilleur coup.
class _Example extends StatelessWidget {
  final String title;
  final GameBlunder item;
  final int index;
  final int count;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const _Example({
    required this.title,
    required this.item,
    required this.index,
    required this.count,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final blunder = item.blunder;
    final game = item.game;
    final letters = l10n.sanPieceLetters;

    String? numbered(String fen, String? uci, int ply) {
      if (uci == null) return null;
      final san = BlunderService.san(fen, uci);
      return san == null ? null : OpeningImprovementService.numbered(ply, san, letters: letters);
    }

    final played = numbered(blunder.fen, blunder.uci, blunder.ply) ?? blunder.uci;
    final after = BlunderService.fenAfter(blunder.fen, blunder.uci);
    final reply = after == null ? null : numbered(after, blunder.replyUci, blunder.ply + 1);
    final best = blunder.bestUci == blunder.uci ? null : numbered(blunder.fen, blunder.bestUci, blunder.ply);
    final end = game.endTime;
    final locale = Localizations.localeOf(context).toString();

    BoardArrow? arrow(String? uci, Color color) =>
        uci == null || uci.length < 4 ? null : BoardArrow(uci.substring(0, 2), uci.substring(2, 4), color);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
        if (end != null)
          Text(l10n.blundersExampleGame(DateFormat.yMd(locale).format(end.toLocal()), game.opponent), style: muted),
        const SizedBox(height: 8),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: ChessBoardView(
              fen: blunder.fen,
              flipped: game.playerColor == 'black',
              arrows: [
                for (final a in [
                  arrow(blunder.bestUci == blunder.uci ? null : blunder.bestUci, _bestArrow),
                  arrow(blunder.replyUci, _replyArrow),
                  arrow(blunder.uci, _blunderArrow),
                ])
                  if (a != null) a,
              ],
              semanticLabel: l10n.blundersBoardLabel(played),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _MoveLine(
            color: _blunderArrow, text: l10n.blundersExamplePlayed(played), textColor: AppTheme.negativeText(context)),
        if (reply != null)
          _MoveLine(
              color: _replyArrow, text: l10n.blundersExampleReply(reply), textColor: AppTheme.warningText(context)),
        if (best != null)
          _MoveLine(color: _bestArrow, text: l10n.blundersExampleBest(best), textColor: AppTheme.positiveText(context)),
        if (count > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onPrevious,
                icon: const Icon(Icons.chevron_left),
                tooltip: MaterialLocalizations.of(context).previousPageTooltip,
              ),
              Text(l10n.blundersExampleOf(index + 1, count), style: muted),
              IconButton(
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right),
                tooltip: MaterialLocalizations.of(context).nextPageTooltip,
              ),
            ],
          ),
      ],
    );
  }
}

class _MoveLine extends StatelessWidget {
  final Color color;
  final String text;
  final Color textColor;

  const _MoveLine({required this.color, required this.text, required this.textColor});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Container(
                width: 14, height: 6, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style:
                      Theme.of(context).textTheme.titleSmall?.copyWith(color: textColor, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      );
}
