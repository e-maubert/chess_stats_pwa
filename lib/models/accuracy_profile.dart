import 'blunder.dart';

/// Précision des coups d'un camp dans une partie, par phase et sous
/// pression du temps (voir PlayerProfileService). Les sommes permettent de
/// regrouper plusieurs parties : précision moyenne = somme / nombre.
class SideAccuracy {
  /// Somme des précisions des coups, par phase ([GamePhase.index]).
  final List<double> sums;

  /// Nombre de coups notés, par phase ([GamePhase.index]).
  final List<int> counts;

  /// Somme des précisions des coups joués sous pression du temps.
  final double pressureSum;

  /// Nombre de coups joués sous pression du temps.
  final int pressureCount;

  /// Pendule connue pour au moins un coup.
  final bool hasClock;

  const SideAccuracy({
    required this.sums,
    required this.counts,
    this.pressureSum = 0,
    this.pressureCount = 0,
    this.hasClock = false,
  });

  /// Le camp est passé au moins une fois sous le seuil de pression du temps.
  bool get pressured => pressureCount > 0;

  Map<String, dynamic> toJson() => {
        's': sums,
        'n': counts,
        'ps': pressureSum,
        'pn': pressureCount,
        'c': hasClock,
      };

  /// null si [json] est illisible.
  static SideAccuracy? fromJson(Object? json) {
    if (json is! Map) return null;
    final sums = json['s'];
    final counts = json['n'];
    if (sums is! List || counts is! List) return null;
    if (sums.length != GamePhase.values.length || counts.length != GamePhase.values.length) return null;
    return SideAccuracy(
      sums: [for (final value in sums) (value as num).toDouble()],
      counts: [for (final value in counts) (value as num).toInt()],
      pressureSum: (json['ps'] as num?)?.toDouble() ?? 0,
      pressureCount: (json['pn'] as num?)?.toInt() ?? 0,
      hasClock: json['c'] == true,
    );
  }
}

/// Précision des coups du joueur et de son adversaire dans une partie, et
/// évaluation de chaque position (pour les moments décisifs, et toute
/// future branche du profil sans refaire l'analyse).
class GameAccuracy {
  final SideAccuracy player;
  final SideAccuracy opponent;

  /// Couleur du joueur ; null pour une analyse gardée avant son ajout.
  final bool? white;

  /// Évaluation (centipions, du point de vue des blancs) de chaque position
  /// de la partie, position initiale comprise ; null pour une analyse
  /// gardée avant son ajout.
  final List<int>? evals;

  const GameAccuracy(this.player, this.opponent, {this.white, this.evals});

  /// Tout ce qu'il faut pour le profil complet.
  bool get complete => white != null && evals != null;

  Map<String, dynamic> toJson() => {
        'p': player.toJson(),
        'o': opponent.toJson(),
        if (white != null) 'w': white,
        if (evals != null) 'e': evals,
      };

  /// null si [json] est illisible.
  static GameAccuracy? fromJson(Object? json) {
    if (json is! Map) return null;
    final player = SideAccuracy.fromJson(json['p']);
    final opponent = SideAccuracy.fromJson(json['o']);
    if (player == null || opponent == null) return null;
    final white = json['w'];
    final evals = json['e'];
    return GameAccuracy(
      player,
      opponent,
      white: white is bool ? white : null,
      evals: evals is List ? [for (final value in evals) (value as num).toInt()] : null,
    );
  }
}
