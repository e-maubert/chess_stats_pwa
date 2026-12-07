import 'dart:convert';

import 'package:chess_stats_pwa/services/country_stats_service.dart';
import 'package:chess_stats_pwa/services/player_country_cache_service.dart';
import 'package:chess_stats_pwa/services/player_country_service.dart';
import 'package:chess_stats_pwa/services/shared_country_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

http.Response _profile(String country) =>
    http.Response(jsonEncode({'country': 'https://api.chess.com/pub/country/$country'}), 200);

String _name(http.Request request) => request.url.pathSegments.last;

/// Adversaires sans identifiant : clé = pseudo en minuscules.
Map<String, String> _byName(List<String> names) => {for (final name in names) name.toLowerCase(): name};

void main() {
  final now = DateTime(2026, 11, 12);
  PlayerCountryCacheService cache() => PlayerCountryCacheService(now: () => now);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('PlayerCountryCacheService', () {
    test('enregistre en minuscules et relit', () async {
      await cache().save({'Alice': 'FR'});
      expect(await cache().load(), {'alice': 'FR'});
    });

    test('entrée expirée après 90 jours, retirée au prochain enregistrement', () async {
      await cache().save({'alice': 'FR'});
      final later = PlayerCountryCacheService(now: () => now.add(const Duration(days: 91)));
      expect(await later.load(), isEmpty);

      await later.save({'bob': 'US'});
      final prefs = await SharedPreferences.getInstance();
      final stored = jsonDecode(prefs.getString(PlayerCountryCacheService.storageKey)!) as Map;
      expect(stored.keys, ['bob']);
    });

    test('valeur illisible : cache vide', () {
      expect(PlayerCountryCacheService.decode('pas du json', now), isEmpty);
    });
  });

  group('PlayerCountryService', () {
    test('résultat par clé, profil chess.com demandé par pseudo en minuscules', () async {
      final calls = <String>[];
      final client = MockClient((request) async {
        calls.add(_name(request));
        return _profile('FR');
      });
      final result =
          await PlayerCountryService(client: client, cache: cache()).countries({'id-alice': 'Alice', 'bob': 'bob'});
      expect(result, {'id-alice': 'FR', 'bob': 'FR'});
      expect(calls..sort(), ['alice', 'bob']);
    });

    test('pays en cache : pas d\'appel', () async {
      await cache().save({'alice': 'DE'});
      final calls = <String>[];
      final client = MockClient((request) async {
        calls.add(_name(request));
        return _profile('FR');
      });
      final result = await PlayerCountryService(client: client, cache: cache()).countries(_byName(['alice', 'bob']));
      expect(result, {'alice': 'DE', 'bob': 'FR'});
      expect(calls, ['bob']);
      expect(await cache().load(), {'alice': 'DE', 'bob': 'FR'});
    });

    test('appels en parallèle, limités à concurrency', () async {
      var running = 0, maxRunning = 0;
      final client = MockClient((request) async {
        running++;
        maxRunning = running > maxRunning ? running : maxRunning;
        await Future<void>.delayed(const Duration(milliseconds: 5));
        running--;
        return _profile('FR');
      });
      final names = [for (var i = 0; i < 20; i++) 'joueur$i'];
      final result = await PlayerCountryService(client: client, cache: cache(), concurrency: 4).countries(_byName(names));
      expect(result.length, 20);
      expect(maxRunning, 4);
    });

    test('429 : on réessaie', () async {
      var attempts = 0;
      final client = MockClient((request) async => ++attempts < 2 ? http.Response('', 429) : _profile('IT'));
      final result = await PlayerCountryService(client: client, cache: cache(), retryDelay: Duration.zero)
          .countries(_byName(['alice']));
      expect(result, {'alice': 'IT'});
      expect(attempts, 2);
    });

    test('échec persistant : pays inconnu, non mis en cache', () async {
      final client = MockClient((request) async => http.Response('', 429));
      final result = await PlayerCountryService(client: client, cache: cache(), retryDelay: Duration.zero)
          .countries(_byName(['alice']));
      expect(result, {'alice': CountryStatsService.unknownCountry});
      expect(await cache().load(), isEmpty);
    });

    test('compte supprimé (404) : pays inconnu, mis en cache', () async {
      final client = MockClient((request) async => http.Response('', 404));
      final result = await PlayerCountryService(client: client, cache: cache()).countries(_byName(['alice']));
      expect(result, {'alice': CountryStatsService.unknownCountry});
      expect(await cache().load(), {'alice': CountryStatsService.unknownCountry});
    });
  });

  group('Table partagée (Supabase)', () {
    const url = 'https://projet.supabase.co';

    const alice = '0a8eca22-9700-11e1-8014-000000000001';
    const bob = '0a8eca22-9700-11e1-8014-000000000002';

    test("pays trouvés dans la table : pas d'appel à chess.com ; les autres y sont ajoutés", () async {
      final chessCalls = <String>[];
      final saved = <dynamic>[];
      final client = MockClient((request) async {
        if (request.url.host == 'projet.supabase.co') {
          expect(request.headers['apikey'], 'cle');
          if (request.url.path.endsWith('get_player_countries')) {
            // Seuls les identifiants chess.com sont demandés, pas les pseudos.
            expect(jsonDecode(request.body), {
              'ids': [alice, bob]
            });
            return http.Response(jsonEncode([
              {'player_id': alice, 'country': 'FR'}
            ]), 200);
          }
          saved.addAll((jsonDecode(request.body) as Map)['entries'] as List);
          return http.Response('', 204);
        }
        chessCalls.add(_name(request));
        return _profile('US');
      });
      final shared = SharedCountryStore(url: url, key: 'cle', client: client);
      final result = await PlayerCountryService(client: client, cache: cache(), shared: shared)
          .countries({alice: 'Alice', bob: 'Bob', 'carol': 'carol'});
      await Future<void>.delayed(Duration.zero);

      expect(result, {alice: 'FR', bob: 'US', 'carol': 'US'});
      expect(chessCalls..sort(), ['bob', 'carol']);
      // Carol (sans identifiant) n'est pas envoyée à la table.
      expect(saved, [
        {'id': bob, 'username': 'bob', 'country': 'US'}
      ]);
      // Seul ce qui a été lu sur chess.com va dans le cache local.
      expect(await cache().load(), {bob: 'US', 'carol': 'US'});
    });

    test('compte introuvable (404) : « inconnu » gardé en local, pas envoyé à la table', () async {
      var saves = 0;
      final client = MockClient((request) async {
        if (request.url.host == 'projet.supabase.co') {
          if (request.url.path.endsWith('save_player_countries')) saves++;
          return http.Response('[]', 200);
        }
        return http.Response('', 404);
      });
      final shared = SharedCountryStore(url: url, key: 'cle', client: client);
      final result =
          await PlayerCountryService(client: client, cache: cache(), shared: shared).countries({alice: 'ancien_pseudo'});
      await Future<void>.delayed(Duration.zero);
      expect(result, {alice: CountryStatsService.unknownCountry});
      expect(saves, 0);
      expect(await cache().load(), {alice: CountryStatsService.unknownCountry});
    });

    test('table indisponible : chess.com prend le relais', () async {
      final client = MockClient((request) async =>
          request.url.host == 'projet.supabase.co' ? http.Response('erreur', 503) : _profile('DE'));
      final shared = SharedCountryStore(url: url, key: 'cle', client: client);
      final result =
          await PlayerCountryService(client: client, cache: cache(), shared: shared).countries({alice: 'alice'});
      expect(result, {alice: 'DE'});
    });
  });
}
