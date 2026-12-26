import 'package:material_ui/material_ui.dart';
import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../models/color_stats.dart';
import '../models/country_game.dart';
import '../services/game_repository.dart';
import '../services/stats_period_service.dart';
import '../viewmodels/color_stats_viewmodel.dart';
import '../viewmodels/compared_player_viewmodel.dart';
import '../viewmodels/player_games_viewmodel.dart';
import '../viewmodels/stats_filter_viewmodel.dart';
import '../viewmodels/stats_period_viewmodel.dart';
import 'result_summary.dart';
import 'stats_filter_selectors.dart';

/// Page principale, « Statistiques de victoire » : victoires / nulles /
/// défaites en barres, pour l'ensemble des parties puis par couleur, ou pour
/// la seule couleur choisie dans l'en-tête. Joueur choisi dans « Comparer à » :
/// ses jauges collées sous celles du joueur affiché, avec les mêmes filtres.
class ColorStatsCard extends StatelessWidget {
  final List<CountryGame> games;

  const ColorStatsCard({super.key, required this.games});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return ChangeNotifierProvider(
      // Nouvelle liste (ex. après « Actualiser ») => nouveau viewmodel.
      key: ObjectKey(games),
      create: (context) => ColorStatsViewModel(
        games,
        timeClassFilter: context.read<TimeClassViewModel>(),
        colorFilter: context.read<PlayerColorViewModel>(),
        openingFilter: context.read<OpeningFilterViewModel>(),
      ),
      child: Consumer<ColorStatsViewModel>(
        builder: (context, viewModel, child) {
          final player = context.watch<ComparisonViewModel?>()?.player;
          final compared = player == null ? null : viewModel.rowsOf(_periodGames(context, player));
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.colorStats,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              for (final (index, row) in viewModel.rows.indexed) ...[
                if (index > 0) const SizedBox(height: 16),
                _summary(
                  _label(row.color, l10n),
                  row.stats,
                  compared: player == null || compared == null
                      ? null
                      : (name: player.username, stats: compared[index].stats),
                ),
              ],
              if (player != null) ...[
                const SizedBox(height: 12),
                Text(
                  _note(context, viewModel, player, l10n),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Parties du joueur comparé sur la période affichée, classées seulement si
  /// c'est le choix du panneau.
  static List<CountryGame> _periodGames(BuildContext context, ComparedPlayer player) => StatsPeriodService.filter(
        player.games,
        context.watch<StatsPeriodViewModel>().period,
        context.read<GameRepository>().now,
        ratedOnly: context.watch<RatedFilterViewModel>().ratedOnly,
      );

  /// Sous les jauges : les deux classements quand une cadence est choisie
  /// (sinon ils se mélangent), et comment lire la comparaison.
  static String _note(
      BuildContext context, ColorStatsViewModel viewModel, ComparedPlayer player, AppLocalizations l10n) {
    final how = l10n.colorStatsComparedHow(player.username);
    final timeClass = viewModel.timeClass;
    if (timeClass == null) return how;
    final now = context.read<GameRepository>().now;
    final shown = context.read<PlayerGamesViewModel>();
    final theirs = player.rating(timeClass, now);
    final mine = ComparedPlayer(shown.username, shown.games ?? const []).rating(timeClass, now);
    if (theirs == null || mine == null) return how;
    final cadence = FilterLabels.inSentence(timeClass, l10n);
    return '${l10n.colorStatsComparedRatings(player.username, '$theirs', '$mine', cadence)} $how';
  }

  String _label(String? color, AppLocalizations l10n) => switch (color) {
        PlayerColorViewModel.white => l10n.withWhite,
        PlayerColorViewModel.black => l10n.withBlack,
        _ => l10n.allGames,
      };

  Widget _summary(String label, ColorStats colorStats, {ComparedResults? compared}) => ResultSummary(
        label: label,
        wins: colorStats.wins,
        draws: colorStats.draws,
        losses: colorStats.losses,
        compared: compared,
      );
}
