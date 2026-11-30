/// Qualité d'un coup du joueur, d'après l'analyse du moteur (voir
/// MoveClassificationService). Ordre = ordre d'affichage de l'anneau.
enum MoveQuality {
  theory,
  genius,
  great,
  onlyMove,
  perfect,
  veryGood,
  decent,
  imprecise,
  mistake,
  miss,
  blunder;

  static MoveQuality? byName(String name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

/// Nombre de coups du joueur par qualité, pour une ou plusieurs parties.
class MoveQualityCounts {
  final Map<MoveQuality, int> counts;

  const MoveQualityCounts(this.counts);

  static const MoveQualityCounts empty = MoveQualityCounts({});

  int operator [](MoveQuality quality) => counts[quality] ?? 0;

  /// Nombre total de coups classés.
  int get total => counts.values.fold(0, (sum, value) => sum + value);

  /// Somme de plusieurs comptes.
  static MoveQualityCounts sum(Iterable<MoveQualityCounts> all) {
    final result = <MoveQuality, int>{};
    for (final counts in all) {
      counts.counts.forEach((quality, count) => result[quality] = (result[quality] ?? 0) + count);
    }
    return MoveQualityCounts(result);
  }

  /// Comptes de la liste [qualities] (les coups non classés, null, sont
  /// ignorés).
  static MoveQualityCounts of(Iterable<MoveQuality?> qualities) {
    final result = <MoveQuality, int>{};
    for (final quality in qualities) {
      if (quality != null) result[quality] = (result[quality] ?? 0) + 1;
    }
    return MoveQualityCounts(result);
  }

  Map<String, int> toJson() => {for (final e in counts.entries) e.key.name: e.value};

  factory MoveQualityCounts.fromJson(Map<String, dynamic> json) {
    final result = <MoveQuality, int>{};
    json.forEach((name, count) {
      final quality = MoveQuality.byName(name);
      if (quality != null && count is int) result[quality] = count;
    });
    return MoveQualityCounts(result);
  }
}
