import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/blunder.dart' show BlunderMotif;
import '../services/blunder_stats_service.dart';
import '../services/goal_service.dart';
import '../services/improvement_scope_service.dart';
import '../services/opening_improvement_service.dart';
import '../services/opening_name_service.dart';
import '../services/player_profile_service.dart';
import '../services/priorities_service.dart';
import '../services/shared_eval_store.dart';
import '../theme/app_theme.dart';
import '../viewmodels/blunder_stats_viewmodel.dart';
import '../viewmodels/opening_improvement_viewmodel.dart';
import 'player_profile_card.dart';
import 'stats_filter_selectors.dart';

/// Carte « Tes priorités » (en tête de l'onglet « Axes d'amélioration ») :
/// les conseils de [PrioritiesService], chacun avec son constat chiffré et
/// un lien vers la carte qui le détaille. Les conseils tirés des résultats
/// s'affichent tout de suite, ceux de Stockfish une seule fois l'analyse
/// finie, pour que l'ordre ne bouge pas sans arrêt.
/// Avec un conseil au plus, un objectif de classement les complète.
/// Sous un ImprovementAnalysisScope.
class PrioritiesCard extends StatelessWidget {
  final ImprovementScope scope;
  final VoidCallback onSeeOpening;
  final VoidCallback onSeeBlunders;
  final VoidCallback onSeeProfile;

  const PrioritiesCard({
    super.key,
    required this.scope,
    required this.onSeeOpening,
    required this.onSeeBlunders,
    required this.onSeeProfile,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final viewModel = context.watch<BlunderStatsViewModel>();
    final timeClass = scope.timeClass;
    final enough = scope.games.length >= PrioritiesService.minGames;
    final running = viewModel.running;
    final profile = running ? null : viewModel.profile;
    final priorities = PrioritiesService.build(
      scope,
      profile: profile,
      blunders: running ? null : viewModel.stats,
    );

    // Conseils tirés de l'analyse Stockfish : préciser sur combien de parties.
    final sampled = priorities.any((p) => _fromEngine(p.kind));
    // Peu de défauts nets : un objectif à la place. Une fois l'analyse finie
    // (d'autres conseils peuvent arriver) et sans filtre de couleur ou
    // d'ouverture (le classement porte sur toutes les parties).
    final goal = !running && priorities.length <= 1 && scope.color == null && scope.opening == null
        ? viewModel.goal
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.prioritiesTitle, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        if (timeClass != null)
          Text(
            l10n.prioritiesScope(
                timeClass == 'daily' ? l10n.recapTimeClassDaily : FilterLabels.timeClass(timeClass, l10n)),
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
          ),
        const SizedBox(height: 8),
        Text(l10n.prioritiesIntro, style: muted),
        const SizedBox(height: 16),
        if (timeClass == null)
          Text(l10n.openingImprovementNoGames, style: muted)
        else if (scope.games.isEmpty)
          Text(l10n.improvementNoFilteredGames, style: muted)
        else if (!enough)
          Text(l10n.prioritiesTooFew(PrioritiesService.minGames), style: muted)
        else ...[
          for (final (index, priority) in priorities.indexed) ...[
            if (index > 0) const Divider(height: 28),
            _PriorityTile(rank: index + 1, priority: priority, onSee: _target(priority.kind)),
          ],
          if (priorities.isEmpty && !running && !viewModel.failed)
            Text(l10n.prioritiesNone, style: theme.textTheme.bodyLarge),
          if (priorities.isNotEmpty && (running || viewModel.failed || sampled)) const SizedBox(height: 16),
          if (running) ...[
            ValueListenableBuilder<double>(
              valueListenable: viewModel.progress,
              builder: (context, value, child) => LinearProgressIndicator(value: value > 0 ? value : null),
            ),
            const SizedBox(height: 8),
            Text(l10n.prioritiesLoading(viewModel.analysedGames, viewModel.targets.length), style: muted),
          ] else if (viewModel.failed)
            Text(l10n.prioritiesIncomplete, style: muted)
          else if (sampled)
            Text(
              l10n.prioritiesSample(profile!.games),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          if (goal != null) ...[
            const SizedBox(height: 16),
            _GoalPanel(goal: goal, timeClass: timeClass, profile: profile!, stats: viewModel.stats, higher: viewModel.higher),
          ],
        ],
      ],
    );
  }

  static bool _fromEngine(PriorityKind kind) => switch (kind) {
        PriorityKind.conversion || PriorityKind.tactics || PriorityKind.blunders => true,
        PriorityKind.opening || PriorityKind.afterLoss || PriorityKind.time => false,
      };

  /// Carte qui détaille le conseil ; null si aucune dans cet onglet.
  VoidCallback? _target(PriorityKind kind) => switch (kind) {
        PriorityKind.opening => onSeeOpening,
        PriorityKind.blunders => onSeeBlunders,
        PriorityKind.time || PriorityKind.conversion || PriorityKind.tactics => onSeeProfile,
        PriorityKind.afterLoss => null,
      };
}

/// Bloc « Ton objectif » : prochain palier de classement, précision comparée
/// à celle de joueurs plus forts si elle est au niveau, point fort à garder,
/// puis comment y arriver (problèmes de tactique, gaffes à réduire).
class _GoalPanel extends StatelessWidget {
  final RatingGoal goal;
  final String timeClass;
  final PlayerProfile profile;
  final BlunderStats stats;

  /// Joueurs plus forts de la base ; null s'ils sont trop peu.
  final LevelProfile? higher;

  const _GoalPanel({
    required this.goal,
    required this.timeClass,
    required this.profile,
    required this.stats,
    required this.higher,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final number = NumberFormat('0.0', Localizations.localeOf(context).toString());
    final timeClassName = timeClass == 'daily' ? l10n.recapTimeClassDaily : FilterLabels.timeClass(timeClass, l10n);
    final higher = this.higher;
    final similar = GoalService.similar(profile.player, higher?.scores);
    final strongest = profile.strongest;
    // Pas à réduire si c'est justement son point fort.
    final blunders = strongest == ProfileAxis.blunderFree ? null : GoalService.blunders(profile.player);
    final change = goal.change;

    return DecoratedBox(
      decoration: BoxDecoration(color: scheme.surfaceContainerHighest, borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flag_outlined, color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    goal.regain
                        ? l10n.goalRegainTitle(goal.target, timeClassName)
                        : l10n.goalNextTitle(goal.target, timeClassName),
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              [
                if (change >= GoalService.notableChange) l10n.goalRising(change),
                if (goal.close) l10n.goalClose(goal.target),
                l10n.goalGap(goal.current, goal.target - goal.current, goal.winsNeeded),
              ].join(' '),
              style: theme.textTheme.bodyLarge,
            ),
            if (similar != null) ...[
              const SizedBox(height: 12),
              _GoalLine(
                icon: Icons.trending_up,
                color: AppTheme.positiveText(context),
                text: l10n.goalAccuracy(
                  number.format(similar.mine),
                  GoalService.higherRating(goal.current),
                  number.format(similar.theirs),
                ),
                detail: l10n.goalAccuracyNote(profile.games, higher!.players),
              ),
            ],
            if (strongest != null) ...[
              const SizedBox(height: 12),
              _GoalLine(
                icon: Icons.star_outline,
                color: AppTheme.positiveText(context),
                text: l10n.goalKeep(PlayerProfileCard.axisGoal(strongest, l10n)),
              ),
            ],
            const SizedBox(height: 16),
            Text(l10n.goalHowTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _GoalLine(
              icon: Icons.extension_outlined,
              color: scheme.primary,
              text: switch (GoalService.puzzleTheme(stats)) {
                null => l10n.goalPuzzles,
                final theme => '${l10n.goalPuzzles} ${l10n.goalPuzzlesTheme(theme.name)}',
              },
            ),
            if (blunders != null) ...[
              const SizedBox(height: 12),
              _GoalLine(
                icon: Icons.track_changes,
                color: scheme.primary,
                text: l10n.goalBlunders(number.format(blunders.current), number.format(blunders.target)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GoalLine extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final String? detail;

  const _GoalLine({required this.icon, required this.color, required this.text, this.detail});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(text, style: theme.textTheme.bodyMedium),
              if (detail case final detail?)
                Text(detail, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}

class _PriorityTile extends StatelessWidget {
  final int rank;
  final ImprovementPriority priority;
  final VoidCallback? onSee;

  const _PriorityTile({required this.rank, required this.priority, required this.onSee});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (title, finding, advice) = _texts(context, l10n);
    final onSee = this.onSee;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: scheme.primaryContainer,
          child: Text(
            '$rank',
            style: theme.textTheme.labelLarge?.copyWith(color: scheme.onPrimaryContainer, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(finding, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant)),
              const SizedBox(height: 6),
              Text(advice, style: theme.textTheme.bodyLarge),
              if (onSee != null)
                TextButton.icon(
                  onPressed: onSee,
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
                  icon: const Icon(Icons.arrow_downward, size: 18),
                  label: Text(switch (priority.kind) {
                    PriorityKind.opening => l10n.prioritiesSeeOpening,
                    PriorityKind.blunders => l10n.prioritiesSeeBlunders,
                    _ => l10n.prioritiesSeeProfile,
                  }),
                ),
            ],
          ),
        ),
      ],
    );
  }

  static int _percent(double share) => (share * 100).round();

  /// Titre, constat et conseil.
  (String, String, String) _texts(BuildContext context, AppLocalizations l10n) {
    final mine = _percent(priority.mine);
    final other = _percent(priority.reference ?? 0);
    final total = priority.total;
    switch (priority.kind) {
      case PriorityKind.opening:
        final opening = priority.opening!;
        return (
          l10n.priorityOpeningTitle(l10n.openingFamilyName(
              OpeningNameService.key(opening.opening), OpeningNameService.fallback(opening.opening))),
          l10n.priorityOpeningFinding(opening.white ? 'white' : 'black', total, mine, other),
          _openingAdvice(context, l10n, opening),
        );
      case PriorityKind.afterLoss:
        return (
          l10n.priorityAfterLossTitle,
          l10n.priorityAfterLossFinding(mine, total, other),
          l10n.priorityAfterLossAdvice,
        );
      case PriorityKind.time:
        return (
          l10n.priorityTimeTitle,
          l10n.priorityTimeFinding(priority.timeouts, total, mine),
          l10n.priorityTimeAdvice,
        );
      case PriorityKind.conversion:
        return (
          l10n.priorityConversionTitle,
          l10n.priorityConversionFinding(mine, total, other),
          l10n.priorityConversionAdvice,
        );
      case PriorityKind.tactics:
        return (
          l10n.priorityTacticsTitle,
          l10n.priorityTacticsFinding(mine, total, other),
          l10n.priorityTacticsAdvice,
        );
      case PriorityKind.blunders:
        final number = NumberFormat('0.0', Localizations.localeOf(context).toString());
        final motif = priority.motif;
        return (
          l10n.priorityBlundersTitle,
          switch (motif?.motif) {
            BlunderMotif.hangingPiece => l10n.priorityBlundersHanging(motif!.count, motif.blunders),
            BlunderMotif.fork => l10n.priorityBlundersFork(motif!.count, motif.blunders),
            BlunderMotif.backRankMate => l10n.priorityBlundersBackRank(motif!.count, motif.blunders),
            null => l10n.priorityBlundersFinding(number.format(priority.mine), number.format(priority.reference)),
          },
          switch (motif?.motif) {
            BlunderMotif.hangingPiece => l10n.priorityBlundersHangingAdvice,
            BlunderMotif.fork => l10n.priorityBlundersForkAdvice,
            BlunderMotif.backRankMate => l10n.priorityBlundersBackRankAdvice,
            null => l10n.priorityBlundersAdvice,
          },
        );
    }
  }

  /// Le coup à corriger trouvé par la carte « Améliorer son ouverture », dès
  /// qu'elle a fini d'analyser cette ouverture.
  String _openingAdvice(BuildContext context, AppLocalizations l10n, ColorOpening opening) {
    final analysis = context.watch<OpeningImprovementViewModel>();
    final result = opening.white ? analysis.white : analysis.black;
    if (analysis.loading || analysis.failed || result == null || result.opening.opening != opening.opening) {
      return l10n.priorityOpeningGeneric;
    }
    final mistake = result.mistake;
    if (mistake == null) return result.notEnoughGames ? l10n.priorityOpeningGeneric : l10n.priorityOpeningSolid;
    final ply = mistake.candidate.ply;
    final letters = l10n.sanPieceLetters;
    return l10n.priorityOpeningMistake(
      OpeningImprovementService.numbered(ply, mistake.candidate.san, letters: letters),
      OpeningImprovementService.numbered(ply, mistake.bestSan, letters: letters),
    );
  }
}
