import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'country_stats_service.dart';
import 'player_country_cache_service.dart';
import 'shared_country_store.dart';

/// Pays des adversaires. L'API chess.com ne le donne que dans le profil de
/// chaque joueur : un appel par adversaire. Chaque adversaire est désigné
/// par sa clé (son identifiant chess.com, qui ne change jamais, à défaut son
/// pseudo en minuscules : CountryGame.opponentKey) ; seul l'appel à
/// chess.com se fait par pseudo. Pour aller vite :
/// - chaque adversaire n'est demandé qu'une fois, même s'il a été joué
///   plusieurs fois ;
/// - les pays déjà connus sont relus du cache local (90 jours) ;
/// - puis de la table partagée entre tous les visiteurs ([SharedCountryStore],
///   si l'app en a une), en un seul appel ;
/// - les autres sont demandés à chess.com [concurrency] à la fois, puis
///   ajoutés au cache local et à la table partagée. Au-delà, chess.com
///   peut répondre 429 (trop de requêtes) : on attend puis on réessaie.
class PlayerCountryService {
  static const String baseUrl = 'https://api.chess.com/pub/player';
  static const int defaultConcurrency = 6;
  static const int maxAttempts = 3;

  final http.Client _client;
  final PlayerCountryCacheService _cache;
  final SharedCountryStore? _shared;
  final int concurrency;
  final Duration retryDelay;

  PlayerCountryService({
    http.Client? client,
    PlayerCountryCacheService? cache,
    SharedCountryStore? shared,
    this.concurrency = defaultConcurrency,
    this.retryDelay = const Duration(milliseconds: 500),
  })  : _client = client ?? http.Client(),
        _cache = cache ?? PlayerCountryCacheService(),
        _shared = shared;

  /// Clé → code pays, pour chaque adversaire de [opponents] (clé → pseudo)
  /// ([CountryStatsService.unknownCountry] si le pays n'a pas pu être lu).
  Future<Map<String, String>> countries(Map<String, String> opponents) async {
    final cached = await _cache.load();
    final result = <String, String>{
      for (final key in opponents.keys)
        if (cached[key] != null) key: cached[key]!,
    };
    // Table partagée : pas recopiée dans le cache local, qui ne garde que
    // ce que cet appareil a lu lui-même sur chess.com (avec sa date).
    final shared = _shared;
    if (shared != null) {
      final unknown = opponents.keys.where((key) => !result.containsKey(key)).toList();
      if (unknown.isNotEmpty) result.addAll(await shared.load(unknown));
    }
    final missing = opponents.keys.where((key) => !result.containsKey(key)).toList();

    // Seules les vraies réponses sont mises en cache, pas les échecs
    // passagers (réseau, 429 persistant), qu'on retentera la fois suivante.
    final fetched = <String, String>{};
    final queue = missing.iterator;
    Future<void> worker() async {
      while (queue.moveNext()) {
        final key = queue.current;
        final country = await _fetch(opponents[key]!);
        result[key] = country ?? CountryStatsService.unknownCountry;
        if (country != null) fetched[key] = country;
      }
    }

    await Future.wait([for (var i = 0; i < concurrency && i < missing.length; i++) worker()]);
    await _cache.save(fetched);
    // Sans attendre : l'affichage n'en dépend pas. « Inconnu » (compte
    // introuvable) reste local : un pseudo périmé ne doit pas fixer ce pays
    // pour tous les visiteurs.
    final shareable = {
      for (final entry in fetched.entries)
        if (entry.value != CountryStatsService.unknownCountry)
          entry.key: (username: opponents[entry.key]!, country: entry.value),
    };
    if (shared != null && shareable.isNotEmpty) unawaited(shared.save(shareable));
    return result;
  }

  /// Code pays d'un joueur ; [CountryStatsService.unknownCountry] si le
  /// compte n'existe plus ; null en cas d'échec passager.
  Future<String?> _fetch(String username) async {
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final response = await _client.get(Uri.parse('$baseUrl/${username.toLowerCase()}'));
        switch (response.statusCode) {
          case 200:
            final country = (json.decode(response.body) as Map<String, dynamic>)['country'];
            return country is String ? country.split('/').last : CountryStatsService.unknownCountry;
          case 404:
          case 410:
            return CountryStatsService.unknownCountry;
          case 429:
          case >= 500:
            break; // réessayer
          default:
            return null;
        }
      } catch (_) {
        // Erreur réseau : réessayer.
      }
      if (attempt < maxAttempts) await Future<void>.delayed(retryDelay * attempt);
    }
    return null;
  }
}
