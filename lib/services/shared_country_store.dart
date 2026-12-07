import 'dart:convert';

import 'package:http/http.dart' as http;

import 'supabase_rpc.dart';

/// Pays des joueurs partagés entre tous les visiteurs, dans la table
/// `players` du projet Supabase (supabase/migrations/001_players.sql), via
/// ses deux fonctions. Seuls les pays encore valides (90 jours) sont relus.
///
/// Les joueurs y sont désignés par leur identifiant chess.com (uuid), qui ne
/// change jamais : les clés qui n'en sont pas (pseudo, faute d'identifiant)
/// sont laissées de côté.
///
/// Simple accélérateur : toute erreur (réseau, base en pause, délai
/// dépassé) revient à ne rien trouver, et l'app interroge alors chess.com.
class SharedCountryStore {
  /// Pseudos au plus par appel (limite des fonctions SQL).
  static const int batchSize = 500;

  /// Au-delà, on n'attend plus la base : chess.com prend le relais (elle
  /// répond d'habitude en moins d'une demi-seconde).
  static const Duration timeout = Duration(seconds: 2);

  final SupabaseRpc _rpc;

  SharedCountryStore({required String url, required String key, http.Client? client})
      : _rpc = SupabaseRpc(url: url, key: key, client: client, timeout: timeout);

  SharedCountryStore._(this._rpc);

  /// Projet configuré ([SupabaseRpc.fromConfig]) ; null sans projet.
  static SharedCountryStore? fromConfig() {
    final rpc = SupabaseRpc.fromConfig(timeout: timeout);
    return rpc == null ? null : SharedCountryStore._(rpc);
  }

  Future<http.Response> _call(String function, Map<String, Object> body) => _rpc.call(function, body);

  /// Identifiant chess.com de joueur (uuid en minuscules).
  static final RegExp _uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');

  static bool isPlayerId(String key) => _uuid.hasMatch(key);

  /// Identifiant → code pays, pour ceux de [keys] connus et encore valides.
  Future<Map<String, String>> load(Iterable<String> keys) async {
    final ids = keys.where(isPlayerId).toList();
    final result = <String, String>{};
    for (var start = 0; start < ids.length; start += batchSize) {
      final batch = ids.sublist(start, (start + batchSize).clamp(0, ids.length));
      try {
        final response = await _call('get_player_countries', {'ids': batch});
        if (response.statusCode != 200) return result;
        for (final row in (jsonDecode(response.body) as List).whereType<Map>()) {
          final id = row['player_id'], country = row['country'];
          if (id is String && country is String) result[id] = country;
        }
      } catch (_) {
        return result;
      }
    }
    return result;
  }

  /// Enregistre [players] (identifiant → pseudo et code pays) lus sur
  /// chess.com. Les échecs sont ignorés.
  Future<void> save(Map<String, ({String username, String country})> players) async {
    final entries = [
      for (final entry in players.entries)
        if (isPlayerId(entry.key))
          {'id': entry.key, 'username': entry.value.username.toLowerCase(), 'country': entry.value.country},
    ];
    for (var start = 0; start < entries.length; start += batchSize) {
      final batch = entries.sublist(start, (start + batchSize).clamp(0, entries.length));
      try {
        await _call('save_player_countries', {'entries': batch});
      } catch (_) {
        return;
      }
    }
  }
}
