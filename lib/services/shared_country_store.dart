import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';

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

  final http.Client _client;
  final String _url;
  final String _key;

  SharedCountryStore({required String url, required String key, http.Client? client})
      : _url = url,
        _key = key,
        _client = client ?? http.Client();

  /// Projet de [SupabaseConfig] ; null s'il n'est pas configuré.
  static SharedCountryStore? fromConfig() => SupabaseConfig.enabled
      ? SharedCountryStore(url: SupabaseConfig.url, key: SupabaseConfig.publicKey)
      : null;

  Future<http.Response> _call(String function, Map<String, Object> body) => _client
      .post(
        Uri.parse('$_url/rest/v1/rpc/$function'),
        headers: {
          'apikey': _key,
          // Clé « anon » (JWT) : à passer aussi ici ; sans effet avec une
          // clé « publishable ».
          if (_key.startsWith('eyJ')) 'Authorization': 'Bearer $_key',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      )
      .timeout(timeout);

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
