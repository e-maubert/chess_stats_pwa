import 'stats_filter_viewmodel.dart';
import 'stats_period_viewmodel.dart';

/// Ensemble des filtres de la page des stats (période, parties classées,
/// cadence, couleur, ouverture) et du choix « Comparer à », pour le panneau
/// des filtres : nombre de choix modifiés et remise à zéro de tous.
class StatsFilters {
  final StatsPeriodViewModel period;
  final RatedFilterViewModel rated;
  final TimeClassViewModel timeClass;
  final PlayerColorViewModel color;
  final OpeningFilterViewModel opening;

  /// Section « Comparer à » ; null hors de la page des stats.
  final ComparisonViewModel? comparison;

  const StatsFilters({
    required this.period,
    required this.rated,
    required this.timeClass,
    required this.color,
    required this.opening,
    this.comparison,
  });

  /// Nombre de filtres différents de leur valeur par défaut.
  int get activeCount => [
        period.isActive,
        rated.isActive,
        timeClass.isActive,
        color.isActive,
        opening.isActive,
        comparison?.isActive ?? false,
      ].where((active) => active).length;

  /// Remet tous les filtres à leur valeur par défaut.
  void resetAll() {
    period.reset();
    rated.reset();
    timeClass.reset();
    color.reset();
    opening.reset();
    comparison?.reset();
  }
}
