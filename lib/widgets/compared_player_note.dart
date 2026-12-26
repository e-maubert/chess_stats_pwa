import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Sous une comparaison avec un joueur choisi : qui est-il ([base]), et où
/// en est l'analyse de ses parties (en attente, en cours, interrompue).
class ComparedPlayerNote extends StatelessWidget {
  final String? base;
  final String name;

  /// Parties analysées, sur [total].
  final int done;
  final int total;
  final bool complete;
  final bool running;
  final bool failed;
  final ValueListenable<double> progress;
  final VoidCallback onRetry;

  const ComparedPlayerNote({
    super.key,
    required this.base,
    required this.name,
    required this.done,
    required this.total,
    required this.complete,
    required this.running,
    required this.failed,
    required this.progress,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (base case final base?) Text(base, style: muted),
        if (running) ...[
          const SizedBox(height: 8),
          ValueListenableBuilder<double>(
            valueListenable: progress,
            builder: (context, value, child) => LinearProgressIndicator(value: value > 0 ? value : null),
          ),
          const SizedBox(height: 4),
          Text(l10n.comparedPlayerLoading(name, done, total), style: muted),
        ] else if (failed) ...[
          Text(l10n.moveQualityError, style: muted),
          TextButton(onPressed: onRetry, child: Text(l10n.retry)),
        ] else if (!complete)
          Text(l10n.comparedPlayerWaiting(name), style: muted)
        else if (done == 0)
          Text(l10n.comparedPlayerUnreadable(name), style: muted),
      ],
    );
  }
}
