import 'package:flutter/foundation.dart';

import '../services/player_link_service.dart';

/// Onglets de la page d'un joueur, avec la page (l'adresse) de chacun.
enum StatsTab {
  stats(PlayerPage.stats),
  improvement(PlayerPage.improvement);

  /// Page à l'adresse de l'onglet : `/<pseudo>` ou `/<pseudo>/improvement`.
  final PlayerPage page;

  const StatsTab(this.page);
}

/// Onglet affiché (stats ou axes d'amélioration), non mémorisé : celui de
/// l'adresse ouverte, sinon les stats.
class StatsTabViewModel extends ChangeNotifier {
  StatsTab _tab;

  StatsTabViewModel([this._tab = StatsTab.stats]);

  StatsTab get tab => _tab;

  void select(StatsTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    notifyListeners();
  }
}
