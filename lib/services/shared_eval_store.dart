import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/accuracy_profile.dart';
import '../models/move_quality.dart';
import 'move_classification_service.dart';
import 'player_profile_service.dart';
import 'supabase_rpc.dart';

/// Analyses Stockfish des parties partagées entre tous les visiteurs, dans
/// la table `game_evals` du projet Supabase
/// (supabase/migrations/002_game_evals.sql).
///
/// Seulement des données brutes : l'évaluation de chaque position par le
/// moteur ([PositionAnalysis]). L'app en tire elle-même la qualité des
/// coups, les gaffes et la précision, et vérifie une analyse relue avant de
/// s'en servir (voir GameMoveAnalyzer.verify).
///
/// Garde aussi, dans la table `game_scores`
/// (supabase/migrations/003_game_scores.sql), les composantes du profil de
/// chaque camp ([SideStats]), base des comparaisons par niveau : elles se
/// recalculent exactement depuis les positions, et sont vérifiées à chaque
/// relecture d'une partie.
///
/// Simple accélérateur : toute erreur revient à ne rien trouver, et la
/// partie est analysée dans le navigateur.
class SharedEvalStore {
  /// Parties au plus par lecture (limite de la fonction SQL).
  static const int batchSize = 100;

  /// Une lecture ramène jusqu'à quelques centaines de Ko.
  static const Duration timeout = Duration(seconds: 4);

  final SupabaseRpc _rpc;

  SharedEvalStore({required String url, required String key, http.Client? client})
      : _rpc = SupabaseRpc(url: url, key: key, client: client, timeout: timeout);

  SharedEvalStore._(this._rpc);

  /// Projet configuré ([SupabaseRpc.fromConfig]) ; null sans projet.
  static SharedEvalStore? fromConfig() {
    final rpc = SupabaseRpc.fromConfig(timeout: timeout);
    return rpc == null ? null : SharedEvalStore._(rpc);
  }

  static final RegExp _gameUrl = RegExp(r'/game/(live|daily)/([0-9]{1,15})(?:[/?#]|$)');

  /// Identifiant de partie de la table (`live/123`, `daily/123`), tiré de
  /// l'adresse chess.com [url] ; null si elle n'en a pas la forme.
  static String? gameId(String? url) {
    final match = url == null ? null : _gameUrl.firstMatch(url);
    return match == null ? null : '${match[1]}/${match[2]}';
  }

  /// Indicateurs d'une position dans la table.
  static const int _bookFlag = 1, _mateFlag = 2;

  /// [positions] dans la forme de la table :
  /// `[éval, meilleur coup, éval du 2e coup, indicateurs]` par position.
  static List<List<Object?>> encode(List<PositionAnalysis> positions) => [
        for (final position in positions)
          [
            _integer(position.cp),
            position.bestUci,
            position.secondCp == null ? null : _integer(position.secondCp!),
            (position.book ? _bookFlag : 0) | (position.mate ? _mateFlag : 0),
          ]
      ];

  /// Dans le navigateur, un entier est un nombre JavaScript : une éval
  /// nulle vue des noirs (`-0`) s'écrirait `-0.0`, que la base refuse.
  static int _integer(int value) => value == 0 ? 0 : value;

  /// Inverse de [encode] ; null si [json] n'en a pas la forme.
  static List<PositionAnalysis>? decode(Object? json) {
    if (json is! List) return null;
    final positions = <PositionAnalysis>[];
    for (final entry in json) {
      if (entry is! List || entry.length != 4) return null;
      final [cp, best, second, flags] = entry;
      if (cp is! int || (best != null && best is! String) || (second != null && second is! int) || flags is! int) {
        return null;
      }
      positions.add(PositionAnalysis(
        cp,
        bestUci: best as String?,
        secondCp: second as int?,
        book: flags & _bookFlag != 0,
        mate: flags & _mateFlag != 0,
      ));
    }
    return positions;
  }

  /// Identifiant de partie → positions, pour celles de [gameIds] analysées
  /// avec [engine].
  Future<Map<String, List<PositionAnalysis>>> load(Iterable<String> gameIds, String engine) async {
    final ids = gameIds.toSet().toList();
    final result = <String, List<PositionAnalysis>>{};
    for (var start = 0; start < ids.length; start += batchSize) {
      final batch = ids.sublist(start, (start + batchSize).clamp(0, ids.length));
      try {
        final response = await _rpc.call('get_game_evals', {'ids': batch, 'engine': engine});
        if (response.statusCode != 200) return result;
        for (final row in (jsonDecode(response.body) as List).whereType<Map>()) {
          final id = row['game_id'];
          final positions = decode(row['positions']);
          if (id is String && positions != null) result[id] = positions;
        }
      } catch (_) {
        return result;
      }
    }
    return result;
  }

  /// Enregistre l'analyse [positions] de la partie [gameId] ; échec ignoré.
  Future<void> save(String gameId, String engine, List<PositionAnalysis> positions) async {
    try {
      await _rpc.call('save_game_eval', {'game_id': gameId, 'engine': engine, 'positions': encode(positions)});
    } catch (_) {
      // Base indisponible : un prochain visiteur l'enregistrera.
    }
  }

  /// Signale une analyse que le moteur local contredit ; échec ignoré.
  Future<void> report(String gameId, String engine) async {
    try {
      await _rpc.call('report_game_eval', {'game_id': gameId, 'engine': engine});
    } catch (_) {
      // Base indisponible : rien à faire.
    }
  }

  /// Lignes `game_scores` au plus par lecture.
  static const int scoresBatchSize = 100;

  /// Composantes [stats] dans la forme de la table (voir
  /// 003_game_scores.sql) : sommes arrondies au centième.
  static Map<String, Object> encodeStats(SideStats stats) {
    final (:accuracy, :moments) = stats;
    double round(double value) => (value * 100).roundToDouble() / 100;
    int flag(bool value) => value ? 1 : 0;
    return {
      's': [for (final sum in accuracy.sums) round(sum)],
      'n': [for (final count in accuracy.counts) _integer(count)],
      'ps': round(accuracy.pressureSum),
      'pn': _integer(accuracy.pressureCount),
      'c': accuracy.hasClock,
      'm': [
        flag(moments.winning),
        flag(moments.converted),
        flag(moments.losing),
        flag(moments.saved),
        _integer(moments.chances),
        _integer(moments.taken),
        _integer(moments.moves),
        _integer(moments.blunders),
      ],
    };
  }

  /// Nombres de coups [counts] par qualité dans la forme de la table (voir
  /// 005_level_move_quality.sql).
  static Map<String, Object> encodeQualities(MoveQualityCounts counts) => {
        'v': MoveClassificationService.version,
        'q': [for (final quality in MoveQuality.values) counts[quality]],
      };

  /// Qualités [stored] (relues dans la table) comparées à [counts] : true
  /// si identiques, false si différentes, null si [stored] est d'une autre
  /// version des règles (ni à vérifier ni à signaler) ou absente.
  static bool? sameQualities(Object? stored, MoveQualityCounts counts) {
    if (stored is! Map || stored['v'] != MoveClassificationService.version) return null;
    final kept = stored['q'];
    final expected = encodeQualities(counts)['q']! as List<int>;
    if (kept is! List || kept.length != expected.length) return false;
    for (var i = 0; i < expected.length; i++) {
      if (kept[i] != expected[i]) return false;
    }
    return true;
  }

  /// [stored] (relu dans la table) correspond-il à [expected]
  /// ([encodeStats]) ? Les sommes, arrondies, à 0,05 près.
  static bool sameStats(Object? stored, Map<String, Object> expected) {
    bool same(Object? a, Object? b) {
      if (a is num && b is num) return (a - b).abs() <= 0.05;
      if (a is List && b is List) {
        if (a.length != b.length) return false;
        for (var i = 0; i < a.length; i++) {
          if (!same(a[i], b[i])) return false;
        }
        return true;
      }
      return a == b;
    }

    if (stored is! Map) return false;
    if (stored.length != expected.length) return false;
    return expected.entries.every((entry) => same(stored[entry.key], entry.value));
  }

  /// (identifiant de partie, camp 'w' / 'b') → joueur et composantes
  /// gardées, pour les parties [gameIds] analysées avec [engine].
  Future<Map<(String, String), KeptScore>> loadScores(
    Iterable<String> gameIds,
    String engine,
  ) async {
    final ids = gameIds.toSet().toList();
    final result = <(String, String), KeptScore>{};
    for (var start = 0; start < ids.length; start += scoresBatchSize) {
      final batch = ids.sublist(start, (start + scoresBatchSize).clamp(0, ids.length));
      try {
        final response = await _rpc.call('get_game_scores', {
          'ids': batch,
          'engine': engine,
          'version': PlayerProfileService.statsVersion,
        });
        if (response.statusCode != 200) return result;
        for (final row in (jsonDecode(response.body) as List).whereType<Map>()) {
          final id = row['game_id'], color = row['color'], player = row['player_id'];
          if (id is String && color is String && player is String) {
            result[(id, color)] = (playerId: player, stats: row['stats'], qualities: row['qualities']);
          }
        }
      } catch (_) {
        return result;
      }
    }
    return result;
  }

  /// Enregistre les lignes [rows] ([ScoreRow.toJson]) ; échec ignoré.
  Future<void> saveScores(List<ScoreRow> rows) async {
    if (rows.isEmpty) return;
    try {
      await _rpc.call('save_game_scores', {'entries': [for (final row in rows) row.toJson()]});
    } catch (_) {
      // Base indisponible : un prochain visiteur les enregistrera.
    }
  }

  /// Signale la ligne du camp [color] de la partie [gameId] ; échec ignoré.
  Future<void> reportScore(String gameId, String engine, String color) async {
    try {
      await _rpc.call('report_game_score', {
        'game_id': gameId,
        'engine': engine,
        'version': PlayerProfileService.statsVersion,
        'color': color,
      });
    } catch (_) {
      // Base indisponible : rien à faire.
    }
  }

  /// Composantes additionnées des parties classées des joueurs de la base
  /// du même niveau ([LevelProfile]) : cadence [timeClass], médiane de leurs
  /// classements sur les [days] derniers jours à [width] points au plus de
  /// [rating], les [perPlayer] parties les plus récentes de chacun, sans le
  /// joueur [exclude] (identifiant chess.com) ; null si la base ne répond
  /// pas.
  Future<LevelProfile?> levelProfile({
    required String timeClass,
    required int rating,
    required int width,
    required int days,
    required int perPlayer,
    String? exclude,
  }) async {
    try {
      final response = await _rpc.call('level_profile', {
        'time_class': timeClass,
        'version': PlayerProfileService.statsVersion,
        'rating': rating,
        'width': width,
        'days': days,
        'per_player': perPlayer,
        if (exclude != null) 'exclude': exclude,
      });
      if (response.statusCode != 200) return null;
      final rows = jsonDecode(response.body);
      return rows is List && rows.isNotEmpty ? LevelProfile.fromJson(rows.first) : null;
    } catch (_) {
      return null;
    }
  }

  /// Qualité des coups additionnée des parties classées des joueurs de la
  /// base du même niveau ([LevelMoveQuality]), mêmes règles que
  /// [levelProfile] ; null si la base (ou sa fonction) ne répond pas.
  Future<LevelMoveQuality?> levelMoveQuality({
    required String timeClass,
    required int rating,
    required int width,
    required int days,
    required int perPlayer,
    String? exclude,
  }) async {
    try {
      final response = await _rpc.call('level_move_quality', {
        'time_class': timeClass,
        'version': PlayerProfileService.statsVersion,
        'quality_version': MoveClassificationService.version,
        'rating': rating,
        'width': width,
        'days': days,
        'per_player': perPlayer,
        if (exclude != null) 'exclude': exclude,
      });
      if (response.statusCode != 200) return null;
      final rows = jsonDecode(response.body);
      return rows is List && rows.isNotEmpty ? LevelMoveQuality.fromJson(rows.first) : null;
    } catch (_) {
      return null;
    }
  }
}

/// Qualité des coups des joueurs de la base du même niveau : leur nombre,
/// celui de leurs parties et les coups additionnés par qualité.
class LevelMoveQuality {
  final int players;
  final int games;
  final MoveQualityCounts counts;

  const LevelMoveQuality(this.players, this.games, this.counts);

  /// Ligne de la fonction `level_move_quality` ; null si illisible.
  static LevelMoveQuality? fromJson(Object? json) {
    if (json is! Map) return null;
    int? read(Object? value) => switch (value) {
          final num value => value.toInt(),
          final String value => int.tryParse(value),
          _ => null,
        };
    final players = read(json['players']), games = read(json['games']);
    final counts = json['counts'];
    if (players == null || games == null || counts is! List || counts.length != MoveQuality.values.length) {
      return null;
    }
    final values = [for (final value in counts) read(value)];
    if (values.contains(null)) return null;
    return LevelMoveQuality(
      players,
      games,
      MoveQualityCounts({
        for (final (index, quality) in MoveQuality.values.indexed)
          if (values[index]! > 0) quality: values[index]!,
      }),
    );
  }
}

/// Ligne de `game_scores` relue pour vérification : joueur, composantes et
/// qualités (null si absentes).
typedef KeptScore = ({String playerId, Object? stats, Object? qualities});

/// Joueurs de la base du même niveau : leur nombre, celui de leurs parties
/// et leurs composantes additionnées.
class LevelProfile {
  final int players;
  final int games;
  final ProfileTotals totals;

  const LevelProfile(this.players, this.games, this.totals);

  /// Ligne de la fonction `level_profile` ; null si illisible.
  static LevelProfile? fromJson(Object? json) {
    if (json is! Map) return null;
    // Les sommes (numeric) peuvent arriver en texte.
    num? read(String key) => switch (json[key]) {
          final num value => value,
          final String value => num.tryParse(value),
          _ => null,
        };
    const keys = [
      'players', 'games', 's0', 's1', 's2', 'n0', 'n1', 'n2', 'ps', 'pn', 'timed', 'pressured', //
      'winning', 'converted', 'losing', 'saved', 'chances', 'taken', 'moves', 'blunders',
    ];
    final values = {for (final key in keys) key: read(key)};
    if (values.values.any((value) => value == null)) return null;
    int integer(String key) => values[key]!.toInt();
    double decimal(String key) => values[key]!.toDouble();
    return LevelProfile(
      integer('players'),
      integer('games'),
      ProfileTotals(
        sums: [decimal('s0'), decimal('s1'), decimal('s2')],
        counts: [integer('n0'), integer('n1'), integer('n2')],
        pressureSum: decimal('ps'),
        pressureCount: integer('pn'),
        timedGames: integer('timed'),
        pressuredGames: integer('pressured'),
        momentGames: integer('games'),
        winning: integer('winning'),
        converted: integer('converted'),
        losing: integer('losing'),
        saved: integer('saved'),
        chances: integer('chances'),
        taken: integer('taken'),
        moves: integer('moves'),
        blunders: integer('blunders'),
      ),
    );
  }

  /// Notes moyennes de ces joueurs.
  ProfileScores get scores => PlayerProfileService.scoresOf(totals);
}

/// Composantes du profil d'un camp dans une partie : précision des coups et
/// moments décisifs (voir PlayerProfileService).
typedef SideStats = ({SideAccuracy accuracy, SideMoments moments});

/// Une ligne de la table `game_scores` : un camp d'une partie.
class ScoreRow {
  final String gameId;
  final String engine;

  /// 'w' ou 'b'.
  final String color;
  final String playerId;
  final int? rating;
  final String timeClass;
  final bool rated;
  final DateTime playedOn;
  final SideStats stats;

  /// Nombre de coups du camp par qualité ; null si inconnu.
  final MoveQualityCounts? qualities;

  const ScoreRow({
    required this.gameId,
    required this.engine,
    required this.color,
    required this.playerId,
    required this.rating,
    required this.timeClass,
    required this.rated,
    required this.playedOn,
    required this.stats,
    this.qualities,
  });

  /// Cadences gardées dans la table.
  static const Set<String> timeClasses = {'bullet', 'blitz', 'rapid', 'daily'};

  Map<String, Object?> toJson() {
    final day = playedOn.toUtc();
    String two(int value) => value.toString().padLeft(2, '0');
    return {
      'game_id': gameId,
      'engine': engine,
      'version': PlayerProfileService.statsVersion,
      'color': color,
      'player_id': playerId,
      'rating': rating,
      'time_class': timeClass,
      'rated': rated,
      'played_on': '${day.year}-${two(day.month)}-${two(day.day)}',
      'stats': SharedEvalStore.encodeStats(stats),
      if (qualities case final qualities?) 'qualities': SharedEvalStore.encodeQualities(qualities),
    };
  }
}
