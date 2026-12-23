import 'package:material_ui/material_ui.dart';
import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:provider/provider.dart';
import '../models/country_game.dart';
import '../services/draw_outcome_service.dart';
import '../services/draw_stats_service.dart';
import '../services/eval_store.dart';
import '../theme/app_theme.dart';
import '../viewmodels/draw_stats_viewmodel.dart';
import '../viewmodels/stats_filter_viewmodel.dart';
import 'visibility_trigger.dart';

/// Page principale, parties nulles en deux parties : leurs raisons
/// (répétition, accord, pat…), puis leur bilan pour le joueur (défaites
/// évitées, nulles équilibrées, victoires manquées), jugé par le moteur dès
/// que la carte est visible. Suit les filtres de l'en-tête.
class DrawStatsCard extends StatelessWidget {
  final List<CountryGame> games;

  const DrawStatsCard({super.key, required this.games});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final textTheme = Theme.of(context).textTheme;

    return ChangeNotifierProvider(
      // Nouvelle liste (ex. après « Actualiser ») => nouveau viewmodel.
      key: ObjectKey(games),
      create: (context) => DrawStatsViewModel(
        games,
        store: context.read<EvalStore?>(),
        timeClassFilter: context.read<TimeClassViewModel>(),
        colorFilter: context.read<PlayerColorViewModel>(),
        openingFilter: context.read<OpeningFilterViewModel>(),
      ),
      child: Consumer<DrawStatsViewModel>(
        builder: (context, viewModel, child) {
          final stats = viewModel.stats;
          final causes = stats.causes;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.drawStats,
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              if (causes.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text(l10n.noDrawData)),
                )
              else ...[
                Text(
                  l10n.drawTotal(
                    stats.draws,
                    stats.games,
                    // Une décimale : les nulles sont une petite part des parties.
                    NumberFormat.decimalPercentPattern(locale: l10n.localeName, decimalDigits: 1)
                        .format(stats.drawRate),
                  ),
                  style: textTheme.bodyLarge,
                ),
                const SizedBox(height: 16),
                _subtitle(context, l10n.drawCausesTitle),
                _bar([for (final (:cause, :count) in causes) (count, AppTheme.drawCauseColor(cause))]),
                const SizedBox(height: 8),
                for (final (:cause, :count) in causes)
                  _legendRow(
                    context,
                    _causeLabel(cause, l10n),
                    _value(count, count / stats.draws, l10n),
                    AppTheme.drawCauseColor(cause),
                  ),
                const SizedBox(height: 20),
                _subtitle(context, l10n.drawBalanceTitle),
                VisibilityTrigger(onVisible: viewModel.start),
                ..._balance(context, viewModel.balance, l10n),
              ],
            ],
          );
        },
      ),
    );
  }

  String _causeLabel(DrawCause cause, AppLocalizations l10n) => switch (cause) {
        DrawCause.repetition => l10n.drawRepetition,
        DrawCause.agreement => l10n.drawAgreement,
        DrawCause.stalemate => l10n.drawStalemate,
        DrawCause.playerOutOfTime => l10n.drawPlayerOutOfTime,
        DrawCause.opponentOutOfTime => l10n.drawOpponentOutOfTime,
        DrawCause.insufficientMaterial => l10n.drawInsufficientMaterial,
        DrawCause.fiftyMoves => l10n.drawFiftyMoves,
        DrawCause.other => l10n.drawOther,
      };

  /// Nombre et part, ex. « 17 (57%) ».
  String _value(int count, double rate, AppLocalizations l10n) =>
      l10n.lossCauseValue(count, '${(rate * 100).toStringAsFixed(0)}%');

  String _outcomeLabel(DrawOutcome outcome, AppLocalizations l10n) => switch (outcome) {
        DrawOutcome.defeatAvoided => l10n.drawDefeatAvoided,
        DrawOutcome.balanced => l10n.drawBalanced,
        DrawOutcome.winMissed => l10n.drawWinMissed,
      };

  /// Bilan des nulles déjà jugées, puis ce qui reste à juger ou n'a pas pu
  /// l'être.
  List<Widget> _balance(BuildContext context, DrawBalance balance, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return [
      if (balance.judged > 0) ...[
        _bar([
          for (final outcome in DrawOutcome.values)
            if (balance.count(outcome) > 0) (balance.count(outcome), AppTheme.drawOutcomeColor(outcome)),
        ]),
        const SizedBox(height: 8),
        for (final outcome in DrawOutcome.values)
          _legendRow(
            context,
            _outcomeLabel(outcome, l10n),
            _value(balance.count(outcome), balance.rate(outcome), l10n),
            AppTheme.drawOutcomeColor(outcome),
          ),
        const SizedBox(height: 4),
      ],
      if (balance.pending > 0) Text(l10n.drawBalancePending(balance.pending), style: muted),
      if (balance.unknown > 0) Text(l10n.drawBalanceUnknown(balance.unknown), style: muted),
      Text(l10n.drawBalanceNote, style: muted),
    ];
  }

  Widget _subtitle(BuildContext context, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
      );

  Widget _bar(List<(int, Color)> parts) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SizedBox(
          height: 12,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Row(
              children: [
                for (final (count, color) in parts) Expanded(flex: count, child: Container(color: color)),
              ],
            ),
          ),
        ),
      );

  Widget _legendRow(BuildContext context, String label, String value, Color color) => ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(label)),
              const SizedBox(width: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      );
}
