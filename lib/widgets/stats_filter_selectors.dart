import 'package:material_ui/material_ui.dart';
import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../models/country_game.dart';
import '../services/improvement_scope_service.dart';
import '../services/opening_filter_service.dart';
import '../services/opening_name_service.dart';
import '../services/player_avatar_service.dart';
import '../theme/app_theme.dart';
import '../viewmodels/compared_player_viewmodel.dart';
import '../viewmodels/stats_filter_viewmodel.dart';
import 'option_toggle.dart';
import 'player_avatar.dart';

/// Libellés des choix des filtres de la page des stats.
class FilterLabels {
  /// Libellé d'une cadence (null = toutes).
  static String timeClass(String? timeClass, AppLocalizations l10n) => switch (timeClass) {
        'bullet' => l10n.timeClassBullet,
        'blitz' => l10n.timeClassBlitz,
        'rapid' => l10n.timeClassRapid,
        _ => l10n.timeClassAll,
      };

  /// Cadence en milieu de phrase : « en blitz ».
  static String inSentence(String timeClass, AppLocalizations l10n) =>
      (timeClass == 'daily' ? l10n.recapTimeClassDaily : FilterLabels.timeClass(timeClass, l10n)).toLowerCase();

  /// Libellé d'une couleur (null = les deux).
  static String color(String? color, AppLocalizations l10n) => switch (color) {
        PlayerColorViewModel.white => l10n.colorFilterWhite,
        PlayerColorViewModel.black => l10n.colorFilterBlack,
        _ => l10n.colorFilterBoth,
      };
}

/// Section « Comparer à » du panneau des filtres : adversaires (par
/// défaut), joueurs du même niveau, ou un joueur cherché par son pseudo ;
/// toucher le choix sélectionné le
/// désélectionne (le joueur seul). Choix empilés, en pleine largeur :
/// des libellés de longueurs très différentes y restent lisibles, sans être réduits.
class ComparisonSelector extends StatelessWidget {
  const ComparisonSelector({super.key});

  /// Libellé d'un choix.
  static String labelOf(ComparisonTarget target, AppLocalizations l10n) => switch (target) {
        ComparisonTarget.none => l10n.comparisonNone,
        ComparisonTarget.opponents => l10n.comparisonOpponents,
        ComparisonTarget.level => l10n.comparisonLevel,
        ComparisonTarget.player => l10n.comparisonPlayer,
      };

  /// Choix proposés (« aucune » s'obtient en désélectionnant).
  static const List<ComparisonTarget> choices = [
    ComparisonTarget.opponents,
    ComparisonTarget.level,
    ComparisonTarget.player,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final viewModel = context.watch<ComparisonViewModel>();
    const height = OptionToggle.height;
    final radius = BorderRadius.circular(height / 2);
    return Semantics(
      label: l10n.comparisonLabel,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, target) in choices.indexed) ...[
            if (index > 0) const SizedBox(height: 6),
            Semantics(
              button: true,
              selected: target == viewModel.target,
              child: Material(
                color: target == viewModel.target ? colors.secondaryContainer : Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: radius,
                  side: BorderSide(color: colors.outlineVariant),
                ),
                child: InkWell(
                  borderRadius: radius,
                  onTap: () => viewModel.toggle(target),
                  child: SizedBox(
                    height: height,
                    child: Center(
                      child: Text(
                        labelOf(target, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: target == viewModel.target ? colors.onSecondaryContainer : colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
          if (viewModel.target == ComparisonTarget.player) ...[
            const SizedBox(height: 14),
            const _ComparedPlayerField(),
          ],
          const SizedBox(height: 6),
          Text(
            l10n.comparisonHint,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

/// Joueur à comparer : champ de recherche par pseudo chess.com, remplacé par
/// la carte du joueur ([_ComparedPlayerCard]) une fois trouvé.
class _ComparedPlayerField extends StatefulWidget {
  const _ComparedPlayerField();

  @override
  State<_ComparedPlayerField> createState() => _ComparedPlayerFieldState();
}

class _ComparedPlayerFieldState extends State<_ComparedPlayerField> {
  late final _controller = TextEditingController(text: context.read<ComparisonViewModel>().query);
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _search() => context.read<ComparisonViewModel>().searchPlayer(_controller.text);

  /// Retour au champ, vide et prêt à la saisie.
  void _change() {
    _controller.clear();
    context.read<ComparisonViewModel>().clearPlayer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewModel = context.watch<ComparisonViewModel>();
    final player = viewModel.player;
    if (player != null) {
      return _ComparedPlayerCard(player: player, profile: viewModel.playerProfile, onChange: _change);
    }
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => _search(),
      decoration: InputDecoration(
        labelText: l10n.comparisonPlayerField,
        isDense: true,
        border: const OutlineInputBorder(),
        errorMaxLines: 3,
        errorText: switch (viewModel.error) {
          null => null,
          ComparedPlayerError.notFound => l10n.comparisonPlayerNotFound(viewModel.query),
          ComparedPlayerError.noGames => l10n.comparisonPlayerNoGames(viewModel.query),
          ComparedPlayerError.samePlayer => l10n.comparisonPlayerSame,
          ComparedPlayerError.unavailable => l10n.comparisonPlayerUnavailable,
        },
        suffixIcon: viewModel.searching
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              )
            : IconButton(icon: const Icon(Icons.search), tooltip: l10n.comparisonPlayerSearch, onPressed: _search),
      ),
    );
  }
}

/// Joueur trouvé : photo, pseudo, nom chess.com s'il en a un et nombre de
/// parties, avec un bouton pour en chercher un autre.
class _ComparedPlayerCard extends StatelessWidget {
  final ComparedPlayer player;
  final PublicProfile? profile;
  final VoidCallback onChange;

  const _ComparedPlayerCard({required this.player, required this.profile, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant);
    final name = profile?.name;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 8, 2, 8),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          // Même violet que sa courbe et sa légende dans les cartes.
          border: Border.all(color: AppTheme.comparedPlayerLine(context), width: 1.5),
        ),
        child: Row(
          children: [
            PlayerAvatar(
              username: player.username,
              url: profile?.avatarUrl,
              size: 44,
              shadow: false,
              htmlPhoto: true,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    player.username,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (name != null) Text(name, style: muted, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(l10n.comparisonPlayerFound(player.games.length), style: muted),
                ],
              ),
            ),
            IconButton(icon: const Icon(Icons.close), tooltip: l10n.comparisonPlayerChange, onPressed: onChange),
          ],
        ),
      ),
    );
  }
}

/// Panneau des filtres, sous la période : parties classées
/// seulement (par défaut) ou toutes les parties.
class RatedSelector extends StatelessWidget {
  /// Affiche « parties classées » quel que soit le choix (onglet « Axes
  /// d'amélioration », qui n'analyse que celles-là).
  final bool fixedRated;

  const RatedSelector({super.key, this.fixedRated = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewModel = context.watch<RatedFilterViewModel>();
    return Semantics(
      label: l10n.ratedFilterLabel,
      container: true,
      child: OptionToggle<bool>(
        options: const [true, false],
        selected: fixedRated || viewModel.ratedOnly,
        labelOf: (ratedOnly) => ratedOnly ? l10n.ratedFilterRated : l10n.ratedFilterAll,
        onChanged: viewModel.select,
        expanded: true,
      ),
    );
  }
}

/// Panneau des filtres, sous les parties classées : choix de la cadence
/// (Toutes / Bullet / Blitz / Rapide), commun à toutes les cartes.
class TimeClassSelector extends StatelessWidget {
  /// Onglet « Axes d'amélioration » : parties qu'il analyse (voir
  /// [ImprovementScopeService.periodGames]). La cadence affichée est alors
  /// celle analysée (la plus jouée si aucune n'est choisie) et « Toutes »
  /// est grisé. null sur l'onglet des stats.
  final List<CountryGame>? improvementGames;

  const TimeClassSelector({super.key, this.improvementGames});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final viewModel = context.watch<TimeClassViewModel>();
    final games = improvementGames;
    return Semantics(
      label: l10n.timeClassLabel,
      container: true,
      child: OptionToggle<String?>(
        options: viewModel.options,
        selected: games == null ? viewModel.timeClass : ImprovementScopeService.timeClass(games, viewModel.timeClass),
        labelOf: (timeClass) => FilterLabels.timeClass(timeClass, l10n),
        onChanged: viewModel.select,
        isEnabled: games == null ? null : (timeClass) => timeClass != null,
        expanded: true,
      ),
    );
  }
}

/// Panneau des filtres, sous la cadence : couleur jouée
/// (Les deux / Blancs / Noirs), commune à toutes les cartes.
class PlayerColorSelector extends StatelessWidget {
  const PlayerColorSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _FilterRow(
      semanticLabel: l10n.colorFilterLabel,
      viewModel: context.watch<PlayerColorViewModel>(),
      labelOf: (color) => FilterLabels.color(color, l10n),
    );
  }
}

/// Panneau des filtres, sous la couleur : menu des ouvertures
/// jouées dans [games] (parties de la période) avec la cadence et la couleur
/// choisies, de la plus jouée à la moins jouée, avec leur nombre de
/// parties : « Toutes les ouvertures », les 5 premières, « Autres
/// ouvertures », puis les suivantes une par une.
///
/// Une ouverture choisie reste proposée (avec « (0) ») même si les autres
/// filtres ne lui laissent aucune partie : le choix ne change pas tout seul.
class OpeningSelector extends StatelessWidget {
  final List<CountryGame> games;

  /// Onglet « Axes d'amélioration » : sans cadence choisie, ouvertures de
  /// la cadence la plus jouée, et celles jouées moins de
  /// [ImprovementScopeService.minGames] fois grisées.
  final bool improvement;

  const OpeningSelector({super.key, required this.games, this.improvement = false});

  static const String _divider = '#divider';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final viewModel = context.watch<OpeningFilterViewModel>();
    final timeClass = context.watch<TimeClassViewModel>().timeClass;
    final options = OpeningFilterService.options(
      games,
      timeClass: improvement ? ImprovementScopeService.timeClass(games, timeClass) : timeClass,
      color: context.watch<PlayerColorViewModel>().color,
    );
    final selected = viewModel.opening;
    final (:top, :othersGames, :rest) = OpeningFilterService.menu(options, selected);

    String familyName(String family) =>
        l10n.openingFamilyName(OpeningNameService.key(family), OpeningNameService.fallback(family));
    DropdownMenuItem<String?> item(String? value, String label) {
      final enabled = !improvement || value == null || ImprovementScopeService.hasEnoughGames(options, value);
      return DropdownMenuItem(
        value: value,
        enabled: enabled,
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: enabled ? null : TextStyle(color: theme.disabledColor),
        ),
      );
    }

    final items = [
      item(null, l10n.openingFilterAll),
      for (final option in top) item(option.family, l10n.openingOptionCount(familyName(option.family), option.games)),
      if (othersGames != null)
        item(OpeningFilterService.others, l10n.openingOptionCount(l10n.openingFilterOthers, othersGames)),
      if (rest.isNotEmpty) ...[
        const DropdownMenuItem(value: _divider, enabled: false, child: Divider()),
        for (final option in rest)
          item(option.family, l10n.openingOptionCount(familyName(option.family), option.games)),
      ],
    ];

    return Container(
      height: OptionToggle.height,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: selected == null ? null : theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(OptionToggle.height / 2),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Semantics(
        label: l10n.openingFilterLabel,
        container: true,
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String?>(
            value: selected,
            items: items,
            isDense: true,
            isExpanded: true,
            // Après un choix, le menu garde le focus : sans cela, un
            // rectangle gris (plus petit que le champ arrondi) restait
            // affiché, visible surtout sur « Toutes les ouvertures ».
            focusColor: Colors.transparent,
            menuMaxHeight: 420,
            borderRadius: BorderRadius.circular(12),
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurface),
            onChanged: (value) {
              if (value != _divider) viewModel.select(value);
            },
          ),
        ),
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final String semanticLabel;
  final ChoiceFilterViewModel viewModel;
  final String Function(String?) labelOf;

  const _FilterRow({required this.semanticLabel, required this.viewModel, required this.labelOf});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      container: true,
      child: OptionToggle<String?>(
        options: viewModel.options,
        selected: viewModel.value,
        labelOf: labelOf,
        onChanged: viewModel.select,
        expanded: true,
      ),
    );
  }
}
