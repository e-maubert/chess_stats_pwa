import 'dart:math' as math;

import '../models/blunder.dart' show BlunderMotif;
import '../models/country_game.dart';
import 'blunder_stats_service.dart';
import 'eco_service.dart';
import 'improvement_scope_service.dart';
import 'loss_stats_service.dart';
import 'opening_improvement_service.dart';
import 'player_profile_service.dart';
import 'scouting_service.dart';

enum PriorityKind { opening, afterLoss, time, conversion, tactics, blunders }

/// Un conseil de la carte « Tes priorités » et les chiffres qui le
/// justifient.
class ImprovementPriority {
  final PriorityKind kind;

  /// Points perdus par partie, en ordre de grandeur (1 = une victoire) :
  /// ne sert qu'à classer les conseils entre eux, jamais affiché.
  final double cost;

  /// Valeur du joueur et valeur de comparaison : parts de 0 à 1, ou gaffes
  /// pour 100 coups ([PriorityKind.blunders]). [reference] est nulle pour
  /// [PriorityKind.time] (seulement un seuil interne).
  final double mine;
  final double? reference;

  /// Nombre de cas à l'origine de [mine] : parties, défaites, positions
  /// gagnantes, erreurs adverses ou coups joués.
  final int total;

  /// Ouverture concernée ([PriorityKind.opening]).
  final ColorOpening? opening;

  /// Motif de gaffe le plus fréquent, le nombre de gaffes de ce type et de
  /// gaffes en tout ([PriorityKind.blunders]) ; null si aucun ne ressort.
  final ({BlunderMotif motif, int count, int blunders})? motif;

  /// Défaites au temps ([PriorityKind.time]).
  final int timeouts;

  const ImprovementPriority({
    required this.kind,
    required this.cost,
    required this.mine,
    this.reference,
    required this.total,
    this.opening,
    this.motif,
    this.timeouts = 0,
  });
}

/// Carte « Tes priorités » : les défauts nets du joueur, du plus coûteux au
/// moins coûteux. Un défaut n'est retenu qu'avec assez de cas et un écart
/// qui dépasse le hasard ([_clear]) : mieux vaut deux conseils fiables que
/// cinq douteux.
class PrioritiesService {
  /// Conseils affichés au plus.
  static const int maxPriorities = 5;

  /// Parties minimum pour conseiller quoi que ce soit.
  static const int minGames = 10;

  /// Parties minimum dans l'ouverture, et dans les autres de même couleur.
  static const int minOpeningGames = 10;

  /// Écart minimum entre deux taux (victoires, conversion).
  static const double minRateGap = 0.08;

  /// Défaites au temps minimum, et part des défaites au-delà de la part
  /// habituelle de la cadence.
  static const int minTimeouts = 5;
  static const double minTimeoutExcess = 0.1;

  /// Part des défaites au temps considérée comme habituelle : elles sont
  /// bien plus fréquentes en cadence rapide.
  static const Map<String, double> usualTimeoutShare = {'bullet': 0.35, 'blitz': 0.2, 'rapid': 0.1};

  /// Positions gagnantes minimum, de chaque côté.
  static const int minWinningGames = 8;

  /// Erreurs adverses à punir minimum, et écart minimum.
  static const int minChances = 30;
  static const double minTacticsGap = 0.05;

  /// Gaffes minimum, rapport au taux des adversaires à partir duquel le
  /// joueur gaffe trop, et part des gaffes à partir de laquelle un motif
  /// ressort.
  static const int minBlunders = 5;
  static const double blunderRatio = 1.2;
  static const int minMotifBlunders = 3;
  static const double minMotifShare = 0.25;

  /// Valeur approchée, en points de partie, d'une défaite au temps évitée,
  /// d'une erreur adverse punie et d'une gaffe évitée (une gaffe fait perdre
  /// au moins 20 % de chances de gain).
  static const double _timeoutValue = 0.5;
  static const double _tacticValue = 0.1;
  static const double _blunderValue = 0.25;

  /// Conseils pour les parties [scope]. [profile] et [blunders] (analyse
  /// Stockfish des parties récentes) restent null tant qu'elle n'est pas
  /// finie : les conseils qui en dépendent sont alors absents.
  static List<ImprovementPriority> build(ImprovementScope scope, {PlayerProfile? profile, BlunderStats? blunders}) {
    final games = scope.games;
    if (games.length < minGames) return const [];
    final analysed = profile != null && profile.games >= minGames;
    final found = [
      _opening(games, white: true),
      _opening(games, white: false),
      // Une couleur ou une ouverture isolée coupe les séries de parties.
      if (scope.color == null && scope.opening == null) _afterLoss(games),
      _time(games, scope.timeClass),
      if (analysed) ...[
        _conversion(profile),
        _tactics(profile),
        _blunders(profile, blunders),
      ],
    ].nonNulls.toList()
      ..sort((a, b) {
        final byCost = b.cost.compareTo(a.cost);
        return byCost != 0 ? byCost : a.kind.index.compareTo(b.kind.index);
      });
    return found.take(maxPriorities).toList();
  }

  /// [low] (sur [lowCount] cas) est nettement sous [high] (sur [highCount]) :
  /// écart d'au moins [minGap] et supérieur à l'erreur type.
  static bool _clear(double low, int lowCount, double high, int highCount, {double minGap = minRateGap}) {
    if (lowCount == 0 || highCount == 0) return false;
    final gap = high - low;
    final pooled = (low * lowCount + high * highCount) / (lowCount + highCount);
    final error = math.sqrt(pooled * (1 - pooled) * (1 / lowCount + 1 / highCount));
    return gap >= minGap && gap > error;
  }

  /// Ouverture la plus jouée avec une couleur (celle analysée par la carte
  /// « Améliorer son ouverture »), si le joueur y gagne nettement moins que
  /// dans ses autres parties de cette couleur.
  static ImprovementPriority? _opening(List<CountryGame> games, {required bool white}) {
    final main = OpeningImprovementService.mainOpening(games, white: white);
    if (main == null || main.opening == EcoService.unknown) return null;
    final results = GameResults.of(main.games);
    final others = GameResults.of(
      games.where((g) => (g.playerColor == 'white') == white && g.opening != main.opening),
    );
    if (results.games < minOpeningGames || others.games < minOpeningGames) return null;
    if (!_clear(results.winRate, results.games, others.winRate, others.games)) return null;
    return ImprovementPriority(
      kind: PriorityKind.opening,
      cost: (others.winRate - results.winRate) * results.games / games.length,
      mine: results.winRate,
      reference: others.winRate,
      total: results.games,
      opening: main,
    );
  }

  static ImprovementPriority? _afterLoss(List<CountryGame> games) {
    final sorted = [
      for (final game in games)
        if (game.endTime != null) game
    ]..sort((a, b) => a.endTime!.compareTo(b.endTime!));
    final tilt = ScoutingService.tilt(sorted);
    final after = tilt.afterLoss, overall = tilt.overall;
    if (tilt.kind != TiltKind.tilts) return null;
    if (!_clear(after.winRate, after.games, overall.winRate, overall.games)) return null;
    return ImprovementPriority(
      kind: PriorityKind.afterLoss,
      cost: (overall.winRate - after.winRate) * after.games / games.length,
      mine: after.winRate,
      reference: overall.winRate,
      total: after.games,
    );
  }

  static ImprovementPriority? _time(List<CountryGame> games, String? timeClass) {
    final usual = usualTimeoutShare[timeClass];
    if (usual == null) return null;
    final losses = games.where((g) => g.result == 'loss').toList();
    final timeouts = losses.where((g) => g.lossCause == LossStatsService.timeout).length;
    if (timeouts < minTimeouts) return null;
    final share = timeouts / losses.length;
    if (share < usual + minTimeoutExcess) return null;
    return ImprovementPriority(
      kind: PriorityKind.time,
      cost: (timeouts - usual * losses.length) / games.length * _timeoutValue,
      mine: share,
      total: losses.length,
      timeouts: timeouts,
    );
  }

  /// Part et nombre de cas d'une branche du profil, pour le joueur et ses
  /// adversaires ; null si l'un des deux n'est pas noté.
  static ({double mine, int count, double theirs, int theirCount})? _shares(PlayerProfile profile, ProfileAxis axis) {
    final mine = profile.player[axis], theirs = profile.opponents[axis];
    if (mine == null || theirs == null) return null;
    return (
      mine: mine / 100,
      count: profile.player.moves[axis] ?? 0,
      theirs: theirs / 100,
      theirCount: profile.opponents.moves[axis] ?? 0,
    );
  }

  static ImprovementPriority? _conversion(PlayerProfile profile) {
    final shares = _shares(profile, ProfileAxis.conversion);
    if (shares == null || shares.count < minWinningGames || shares.theirCount < minWinningGames) return null;
    if (!_clear(shares.mine, shares.count, shares.theirs, shares.theirCount)) return null;
    return ImprovementPriority(
      kind: PriorityKind.conversion,
      cost: (shares.theirs - shares.mine) * shares.count / profile.games,
      mine: shares.mine,
      reference: shares.theirs,
      total: shares.count,
    );
  }

  static ImprovementPriority? _tactics(PlayerProfile profile) {
    final shares = _shares(profile, ProfileAxis.tactics);
    if (shares == null || shares.count < minChances || shares.theirCount < minChances) return null;
    if (!_clear(shares.mine, shares.count, shares.theirs, shares.theirCount, minGap: minTacticsGap)) return null;
    return ImprovementPriority(
      kind: PriorityKind.tactics,
      cost: (shares.theirs - shares.mine) * shares.count / profile.games * _tacticValue,
      mine: shares.mine,
      reference: shares.theirs,
      total: shares.count,
    );
  }

  /// Un seul conseil sur les gaffes : le joueur en fait nettement plus que
  /// ses adversaires, ou un même motif revient souvent.
  static ImprovementPriority? _blunders(PlayerProfile profile, BlunderStats? stats) {
    final player = profile.player, opponents = profile.opponents;
    if (player.playedMoves == 0 || opponents.playedMoves == 0) return null;
    final mine = player.blunders / player.playedMoves;
    final theirs = opponents.blunders / opponents.playedMoves;
    final tooMany = player.blunders >= minBlunders && mine >= theirs * blunderRatio;

    final group = stats == null || stats.total < minBlunders ? null : stats.byMotif.firstOrNull;
    final recurring = group != null &&
        group.$2.length >= minMotifBlunders &&
        group.$2.length >= stats!.total * minMotifShare;
    if (!tooMany && !recurring) return null;

    final excess = tooMany ? (mine - theirs) * player.playedMoves : 0.0;
    // Motif récurrent : objectif raisonnable, en éviter la moitié.
    final avoidable = recurring ? group.$2.length / 2 : 0.0;
    return ImprovementPriority(
      kind: PriorityKind.blunders,
      cost: math.max(excess, avoidable) / profile.games * _blunderValue,
      mine: 100 * mine,
      reference: 100 * theirs,
      total: player.playedMoves,
      motif: recurring ? (motif: group.$1, count: group.$2.length, blunders: stats.total) : null,
    );
  }
}
