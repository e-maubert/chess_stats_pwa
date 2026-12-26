import 'package:material_ui/material_ui.dart';
import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import '../models/color_stats.dart';
import '../theme/app_theme.dart';
import 'result_bar.dart';

/// Résultats d'un joueur comparé.
typedef ComparedResults = ({String name, ColorStats stats});

/// Libellé + nombre de parties, puis barre victoires / nulles / défaites et
/// pourcentages (avec le nombre de parties), comme sur la page des
/// statistiques par pays.
class ResultSummary extends StatelessWidget {
  final String label;
  final int wins;
  final int draws;
  final int losses;

  /// Joueur comparé : sa barre, plus fine et estompée, collée sous celle du
  /// joueur affiché, puis les pourcentages de chacun à son nom. null = aucun.
  final ComparedResults? compared;

  const ResultSummary({
    super.key,
    required this.label,
    required this.wins,
    required this.draws,
    required this.losses,
    this.compared,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final compared = this.compared;
    final total = wins + draws + losses;
    final comparedTotal = compared?.stats.totalGames ?? 0;
    const corner = Radius.circular(6);
    // Pourcentage suivi du nombre de parties : « 6% » seul parle peu.
    String percent(int count, int total) =>
        l10n.resultRateWithCount('${(count * 100 / total).toStringAsFixed(0)}%', count);

    String rates(int wins, int draws, int losses) {
      final total = wins + draws + losses;
      if (total == 0) return l10n.played(0);
      return l10n.countryResultRates(percent(wins, total), percent(draws, total), percent(losses, total));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.titleSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(l10n.played(total), style: theme.textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 6),
        if (total > 0)
          ResultBar(
            wins: wins,
            draws: draws,
            losses: losses,
            width: double.infinity,
            borderRadius: comparedTotal > 0 ? const BorderRadius.vertical(top: corner) : null,
          ),
        if (compared != null && comparedTotal > 0) ...[
          // Filet : sans lui, deux segments de même couleur se confondent.
          const SizedBox(height: 1),
          ResultBar(
            wins: compared.stats.wins,
            draws: compared.stats.draws,
            losses: compared.stats.losses,
            width: double.infinity,
            height: 7,
            borderRadius: total > 0 ? const BorderRadius.vertical(bottom: corner) : null,
            opacity: AppTheme.opponentRingOpacity,
          ),
        ],
        if (total > 0 || compared != null) const SizedBox(height: 4),
        if (compared != null) ...[
          Text(l10n.colorStatsNamed(l10n.profileYou, rates(wins, draws, losses)), style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            l10n.colorStatsNamed(
                compared.name, rates(compared.stats.wins, compared.stats.draws, compared.stats.losses)),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ] else if (total > 0)
          Text(rates(wins, draws, losses), style: theme.textTheme.bodySmall),
      ],
    );
  }
}
