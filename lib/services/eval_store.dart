import 'package:sembast/sembast.dart';

import '../models/accuracy_profile.dart';
import '../models/blunder.dart';
import '../models/move_quality.dart';
import 'position_evaluator.dart';

/// Évaluations de positions gardées dans le stockage local (IndexedDB dans
/// le navigateur), d'une visite à l'autre et pour tous les joueurs
/// consultés : les positions d'ouverture reviennent sans cesse.
///
/// Cache durable, pas source de vérité : le navigateur peut l'effacer, et
/// une erreur de stockage (navigation privée…) revient à ne rien avoir
/// gardé.
class EvalStore {
  /// Version de la forme des données ; à incrémenter si elle change (les
  /// évaluations gardées sont alors effacées).
  static const int schemaVersion = 1;
  static const String defaultName = 'chess_stats_evals.db';

  final DatabaseFactory _factory;
  final String name;
  Future<Database>? _database;

  final _evals = stringMapStoreFactory.store('evals');

  /// Qualité des coups et gaffes par partie (clé : [moveQualityKey]).
  final _moveQualities = stringMapStoreFactory.store('move_quality');

  /// Évaluation de la position qui juge une partie nulle (clé :
  /// [drawEvalKey]), par le moteur local : à part de [_evals], qui sert de
  /// base d'ouvertures et ne garde que les évaluations de Lichess.
  final _drawEvals = stringMapStoreFactory.store('draw_evals');

  EvalStore(this._factory, {this.name = defaultName});

  Future<Database> get _db => _database ??= _factory.openDatabase(
        name,
        version: schemaVersion,
        onVersionChanged: (db, oldVersion, newVersion) async {
          if (oldVersion != 0 && oldVersion != newVersion) {
            await _evals.drop(db);
            await _moveQualities.drop(db);
            await _drawEvals.drop(db);
          }
        },
      );

  /// Évaluation gardée de la position [fen], null si aucune.
  Future<PositionEval?> get(String fen) async {
    try {
      final record = await _evals.record(fen).get(await _db);
      if (record == null) return null;
      return PositionEval(record['cp'] as int, record['best'] as String?);
    } catch (_) {
      return null;
    }
  }

  /// Version des règles de classement des coups (et des gaffes) : à
  /// incrémenter quand elles changent, ou quand ce qui est gardé change (les
  /// parties sont alors analysées de nouveau). 3 : détail des gaffes.
  static const int moveQualityVersion = 3;

  static String get _moveQualityPrefix => 'v$moveQualityVersion|';

  /// Clé de la partie [gameId] vue par le joueur [white].
  static String moveQualityKey(String gameId, {required bool white}) =>
      '$_moveQualityPrefix${white ? 'w' : 'b'}|$gameId';

  /// Analyse gardée pour [key] ([moveQualityKey]) : qualité des coups et
  /// gaffes ; null si aucune.
  Future<GameMoveAnalysis?> getMoveAnalysis(String key) async {
    try {
      final record = await _moveQualities.record(key).get(await _db);
      final counts = record?['counts'];
      if (counts is! Map) return null;
      final blunders = record?['blunders'];
      final opponentCounts = record?['opponentCounts'];
      return GameMoveAnalysis(
        MoveQualityCounts.fromJson(Map<String, dynamic>.from(counts)),
        [
          if (blunders is List)
            for (final json in blunders.whereType<Map>()) Blunder.fromJson(Map<String, dynamic>.from(json)),
        ].whereType<Blunder>().toList(),
        GameAccuracy.fromJson(record?['accuracy']),
        opponentCounts is Map ? MoveQualityCounts.fromJson(Map<String, dynamic>.from(opponentCounts)) : null,
      );
    } catch (_) {
      return null;
    }
  }

  /// Garde l'analyse [analysis] pour [key] ; [end] : fin de la partie, pour
  /// la purge.
  Future<void> putMoveAnalysis(String key, GameMoveAnalysis analysis, {DateTime? end}) async {
    try {
      await _moveQualities.record(key).put(await _db, {
        'counts': analysis.counts.toJson(),
        'blunders': [for (final blunder in analysis.blunders) blunder.toJson()],
        'accuracy': analysis.accuracy?.toJson(),
        if (analysis.opponentCounts case final opponent?) 'opponentCounts': opponent.toJson(),
        'end': end?.millisecondsSinceEpoch,
      });
    } catch (_) {
      // Stockage indisponible : la partie sera analysée de nouveau.
    }
  }

  /// Supprime la qualité des coups des parties terminées avant [oldest]
  /// (plus conservées, comme les parties elles-mêmes), sans date, ou
  /// calculée avec d'anciennes règles.
  Future<void> purgeMoveQualities(DateTime oldest) async {
    try {
      final db = await _db;
      final limit = oldest.millisecondsSinceEpoch;
      final records = await _moveQualities.find(db);
      final expired = [
        for (final record in records)
          if (!record.key.startsWith(_moveQualityPrefix) || ((record.value['end'] as int?) ?? 0) < limit) record.key
      ];
      if (expired.isNotEmpty) await _moveQualities.records(expired).delete(db);
    } catch (_) {
      // Stockage indisponible : rien à nettoyer.
    }
  }

  /// Clé de la position [fen] évaluée par le moteur [engine]
  /// (ChessEngine.id) : d'autres réglages donnent une autre évaluation.
  static String drawEvalKey(String engine, String fen) => '$engine|$fen';

  /// Évaluation gardée pour [key] ([drawEvalKey]), en centipions du point de
  /// vue des blancs ; null si aucune.
  Future<int?> getDrawEval(String key) async {
    try {
      return (await _drawEvals.record(key).get(await _db))?['cp'] as int?;
    } catch (_) {
      return null;
    }
  }

  /// Garde l'évaluation [cp] pour [key] ; [end] : fin de la partie, pour la
  /// purge.
  Future<void> putDrawEval(String key, int cp, {DateTime? end}) async {
    try {
      await _drawEvals.record(key).put(await _db, {'cp': cp, 'end': end?.millisecondsSinceEpoch});
    } catch (_) {
      // Stockage indisponible : la position sera évaluée de nouveau.
    }
  }

  /// Supprime les évaluations des nulles terminées avant [oldest], ou sans
  /// date.
  Future<void> purgeDrawEvals(DateTime oldest) async {
    try {
      final db = await _db;
      final limit = oldest.millisecondsSinceEpoch;
      final expired = [
        for (final record in await _drawEvals.find(db))
          if (((record.value['end'] as int?) ?? 0) < limit) record.key
      ];
      if (expired.isNotEmpty) await _drawEvals.records(expired).delete(db);
    } catch (_) {
      // Stockage indisponible : rien à nettoyer.
    }
  }

  /// Garde l'évaluation [eval] de la position [fen].
  Future<void> put(String fen, PositionEval eval) async {
    try {
      await _evals.record(fen).put(await _db, {'cp': eval.cp, 'best': eval.bestUci});
    } catch (_) {
      // Stockage indisponible : l'évaluation sera redemandée.
    }
  }
}
