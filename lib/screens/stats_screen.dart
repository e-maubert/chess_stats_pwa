import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/country_game.dart';
import '../services/game_repository.dart';
import '../services/player_avatar_service.dart';
import '../services/improvement_scope_service.dart';
import '../services/layout_service.dart';
import '../services/player_country_service.dart';
import '../services/player_link_service.dart';
import '../services/position_evaluator.dart';
import '../services/shared_country_store.dart';
import '../viewmodels/opening_improvement_viewmodel.dart';
import '../viewmodels/player_games_viewmodel.dart';
import '../viewmodels/stats_filter_viewmodel.dart';
import '../viewmodels/stats_period_viewmodel.dart';
import '../viewmodels/stats_tab_viewmodel.dart';
import '../viewmodels/theme_viewmodel.dart';
import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import '../widgets/improvement_display.dart';
import '../widgets/player_app_bar_title.dart';
import '../widgets/share_player.dart';
import '../widgets/stats_display.dart';
import '../widgets/theme_toggle_button.dart';
import '../widgets/stats_filter_panel.dart';
import 'player_route.dart';

class StatsScreen extends StatelessWidget {
  final String username;

  /// Parties déjà chargées par l'écran de recherche (stockées ou
  /// téléchargées), affichées tout de suite.
  final List<CountryGame>? initialGames;

  /// [initialGames] viennent d'être téléchargées : pas de mise à jour à
  /// l'ouverture.
  final bool upToDate;

  /// Onglet ouvert au départ (axes d'amélioration pour l'adresse
  /// `/<pseudo>/improvement`).
  final StatsTab initialTab;

  const StatsScreen({
    Key? key,
    required this.username,
    this.initialGames,
    this.upToDate = false,
    this.initialTab = StatsTab.stats,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => PlayerGamesViewModel(
            context.read<GameRepository>(),
            username,
            initialGames: initialGames,
            upToDate: upToDate,
            countryService: PlayerCountryService(shared: SharedCountryStore.fromConfig()),
          ),
        ),
        // Filtres de la page, propres à ce joueur : remis à leur valeur
        // par défaut (1 mois, toutes cadences, les deux couleurs, toutes
        // ouvertures, parties classées) pour chaque joueur consulté, jamais
        // mémorisés.
        ChangeNotifierProvider(create: (_) => StatsPeriodViewModel()),
        ChangeNotifierProvider(create: (_) => RatedFilterViewModel()),
        ChangeNotifierProvider(create: (_) => TimeClassViewModel()),
        ChangeNotifierProvider(create: (_) => PlayerColorViewModel()),
        ChangeNotifierProvider(create: (_) => OpeningFilterViewModel()),
        // « Comparer à » : adversaires par défaut, pour chaque joueur.
        ChangeNotifierProvider(create: (context) => ComparisonViewModel(
            repository: context.read<GameRepository>(),
            profiles: PlayerAvatarService(),
            username: username,
          )),
        // Onglet affiché, et analyse des axes d'amélioration (lancée à la
        // première ouverture de l'onglet).
        ChangeNotifierProvider(create: (_) => StatsTabViewModel(initialTab)),
        ChangeNotifierProvider(create: (context) => OpeningImprovementViewModel(context.read<PositionEvaluator>())),
      ],
      child: _StatsScaffold(username: username),
    );
  }
}

/// Page des stats et ses filtres : panneau fixe à gauche sur grand écran ;
/// sur mobile et tablette, tiroir glissant ouvert par le bouton en haut à
/// gauche (menu : filtres puis section « Plus ») ou par le résumé des
/// filtres sous la barre du haut.
class _StatsScaffold extends StatelessWidget {
  final String username;

  const _StatsScaffold({required this.username});

  /// Largeur du panneau des filtres fixe (grand écran).
  static const double _panelWidth = 300;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final wide = LayoutService.columnCount(width) > 1;
    final canPop = Navigator.of(context).canPop();

    return Consumer<PlayerGamesViewModel>(
      builder: (context, viewModel, child) {
        final now = context.read<GameRepository>().now;
        final tab = context.watch<StatsTabViewModel>().tab;
        // Parties du menu des ouvertures : celles de la période choisie, ou
        // sur l'onglet « Axes d'amélioration », celles qu'il analyse
        // (classées, 3 derniers mois).
        final periodGames = viewModel.games == null
            ? const <CountryGame>[]
            : tab == StatsTab.improvement
                ? ImprovementScopeService.periodGames(viewModel.games!, now)
                : viewModel.gamesIn(
                    context.watch<StatsPeriodViewModel>().period,
                    ratedOnly: context.watch<RatedFilterViewModel>().ratedOnly,
                  );
        final body = _body(context, viewModel, l10n);
        final progress = SizedBox(
          height: 2,
          child: viewModel.isUpdating && viewModel.games != null ? const LinearProgressIndicator(minHeight: 2) : null,
        );

        return DefaultTabController(
          length: StatsTab.values.length,
          initialIndex: tab.index,
          child: Scaffold(
            drawer: wide
                ? null
                : Drawer(
                    width: width * 0.88 < 360 ? width * 0.88 : 360,
                    child: SafeArea(
                      child: Builder(
                        builder: (context) => StatsFilterPanel(
                          games: periodGames,
                          now: now,
                          title: l10n.menuTitle,
                          onDone: () => Navigator.of(context).pop(),
                          more: _menuActions(context, viewModel, l10n),
                        ),
                      ),
                    ),
                  ),
            appBar: AppBar(
              // Sur mobile et tablette : retour (si on vient de la recherche)
              // puis bouton des filtres, en haut à gauche.
              automaticallyImplyLeading: wide,
              leadingWidth: !wide && canPop ? 96 : null,
              leading: wide
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [if (canPop) const BackButton(), const StatsFilterButton()],
                    ),
              // Nom de l'app en petit, puis le pseudo dessous : il a toute la
              // largeur pour lui et ne se fait plus rogner sur mobile.
              title: PlayerAppBarTitle(username: username),
              // Sur mobile et tablette, seul le partage reste dans la barre :
              // bilan, mise à jour et thème sont dans la section « Plus » du
              // menu.
              actions: [
                if (wide) ...[
                  _scoutButton(context, viewModel, l10n),
                  _recapButton(context, viewModel, l10n),
                ],
                SharePlayerButton(username: username, page: tab.page),
                if (wide) ...[
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: viewModel.isUpdating ? null : viewModel.update,
                    tooltip: l10n.refresh,
                  ),
                  const ThemeToggleButton(),
                ],
              ],
              // Résumé des filtres (mobile et tablette), puis barre fine pendant
              // la mise à jour en arrière-plan des parties déjà affichées.
              // Onglets (stats, axes d'amélioration), résumé des filtres (mobile
              // et tablette), puis barre fine pendant la mise à jour en
              // arrière-plan des parties déjà affichées.
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(kTextTabBarHeight + (wide ? 0 : StatsFilterSummary.height) + 2),
                child: Column(
                  children: [
                    TabBar(
                      onTap: (index) {
                        final selected = StatsTab.values[index];
                        context.read<StatsTabViewModel>().select(selected);
                        _showAddress(selected);
                      },
                      tabs: [Tab(text: l10n.tabStats), Tab(text: l10n.tabImprovement)],
                    ),
                    if (!wide) StatsFilterSummary(games: periodGames),
                    progress,
                  ],
                ),
              ),
            ),
            body: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        width: _panelWidth,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border(right: BorderSide(color: Theme.of(context).colorScheme.outlineVariant)),
                          ),
                          child: StatsFilterPanel(games: periodGames, now: now),
                        ),
                      ),
                      Expanded(child: body),
                    ],
                  )
                : body,
          ),
        );
      },
    );
  }

  /// Met l'adresse du navigateur sur celle de l'onglet [tab]
  /// (`/<pseudo>` ou `/<pseudo>/improvement`), sans nouvelle entrée dans
  /// l'historique : « Précédent » ne passe pas d'un onglet à l'autre.
  void _showAddress(StatsTab tab) => SystemNavigator.routeInformationUpdated(
        uri: Uri.parse(PlayerLinkService.path(username, page: tab.page)),
        replace: true,
      );

  /// Ouvre [route] au-dessus des stats ; au retour, l'adresse redevient
  /// celle de l'onglet affiché (le navigateur remet celle de la page).
  Future<void> _push(NavigatorState navigator, StatsTabViewModel tabs, Route<void> route) async {
    await navigator.push(route);
    _showAddress(tabs.tab);
  }

  /// Revoir le bilan du dernier mois (montré automatiquement seulement à la
  /// première recherche du joueur).
  void _openRecap(NavigatorState navigator, StatsTabViewModel tabs, PlayerGamesViewModel viewModel) =>
      _push(navigator, tabs, recapRoute(username, viewModel.games!, upToDate: true, fromStats: true));

  /// « Comment battre ce joueur », sur les parties déjà affichées.
  void _openScouting(NavigatorState navigator, StatsTabViewModel tabs, PlayerGamesViewModel viewModel) =>
      _push(navigator, tabs, scoutRoute(username, viewModel.games!, upToDate: true, fromStats: true));

  Widget _scoutButton(BuildContext context, PlayerGamesViewModel viewModel, AppLocalizations l10n) => IconButton(
        icon: const Icon(Icons.emoji_objects_outlined),
        tooltip: l10n.scoutButton,
        onPressed: viewModel.games == null ? null : () => _openScouting(Navigator.of(context), context.read(), viewModel),
      );

  Widget _recapButton(BuildContext context, PlayerGamesViewModel viewModel, AppLocalizations l10n) => IconButton(
        icon: const Icon(Icons.auto_stories_outlined),
        tooltip: l10n.recapReplay,
        onPressed: viewModel.games == null ? null : () => _openRecap(Navigator.of(context), context.read(), viewModel),
      );

  /// Section « Plus » du menu (mobile et tablette) : comment le battre,
  /// bilan, mise à jour,
  /// thème. [context] est celui du tiroir, refermé avant l'action.
  List<Widget> _menuActions(BuildContext context, PlayerGamesViewModel viewModel, AppLocalizations l10n) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final navigator = Navigator.of(context);
    final tabs = context.read<StatsTabViewModel>();
    void closeThen(VoidCallback action) {
      navigator.pop();
      action();
    }

    return [
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.emoji_objects_outlined),
        title: Text(l10n.scoutButton),
        enabled: viewModel.games != null,
        onTap: () => closeThen(() => _openScouting(navigator, tabs, viewModel)),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.auto_stories_outlined),
        title: Text(l10n.recapReplay),
        enabled: viewModel.games != null,
        onTap: () => closeThen(() => _openRecap(navigator, tabs, viewModel)),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.refresh),
        title: Text(l10n.refresh),
        enabled: !viewModel.isUpdating,
        onTap: () => closeThen(viewModel.update),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
        title: Text(isDark ? l10n.switchToLightMode : l10n.switchToDarkMode),
        // Le menu reste ouvert : on voit le thème changer.
        onTap: () => context.read<ThemeViewModel>().toggle(brightness),
      ),
    ];
  }

  Widget _body(BuildContext context, PlayerGamesViewModel viewModel, AppLocalizations l10n) {
    if (viewModel.games != null && context.watch<StatsTabViewModel>().tab == StatsTab.improvement) {
      return ImprovementDisplay(games: viewModel.games!);
    }
    if (viewModel.games != null) {
      final period = context.watch<StatsPeriodViewModel>().period;
      final ratedOnly = context.watch<RatedFilterViewModel>().ratedOnly;
      return Column(
        children: [
          if (viewModel.updateFailed)
            MaterialBanner(
              content: Text(l10n.errorFetchingStats),
              actions: [TextButton(onPressed: viewModel.update, child: Text(l10n.retry))],
            ),
          Expanded(
            child: StatsDisplay(
              games: viewModel.gamesIn(period, ratedOnly: ratedOnly),
              ratingStarts: viewModel.ratingStartsIn(period),
              countryGames: viewModel.countryGamesIn(period, ratedOnly: ratedOnly),
              phaseGames: viewModel.phaseGamesIn(period, ratedOnly: ratedOnly),
              phaseProgress: viewModel.phaseProgress,
            ),
          ),
        ],
      );
    }

    if (viewModel.updateFailed) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              l10n.errorFetchingStats,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: viewModel.update,
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    return const Center(child: CircularProgressIndicator());
  }
}
