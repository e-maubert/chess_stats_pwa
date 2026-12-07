import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/supabase_config.dart';

/// Appel des fonctions SQL du projet Supabase (base partagée entre
/// visiteurs) : les tables ne sont jamais lues ni écrites directement.
class SupabaseRpc {
  final http.Client _client;
  final String _url;
  final String _key;

  /// Au-delà, on n'attend plus la base.
  final Duration timeout;

  SupabaseRpc({
    required String url,
    required String key,
    http.Client? client,
    this.timeout = const Duration(seconds: 2),
  })  : _url = url,
        _key = key,
        _client = client ?? http.Client();

  /// Projet de [SupabaseConfig] ; null s'il n'est pas configuré.
  static SupabaseRpc? fromConfig({Duration timeout = const Duration(seconds: 2)}) => SupabaseConfig.enabled
      ? SupabaseRpc(url: SupabaseConfig.url, key: SupabaseConfig.publicKey, timeout: timeout)
      : null;

  /// Appelle la fonction [function] avec les paramètres [body]. Peut lever
  /// une erreur (réseau, délai dépassé) : à l'appelant de l'ignorer.
  Future<http.Response> call(String function, Map<String, Object> body) => _client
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
}
