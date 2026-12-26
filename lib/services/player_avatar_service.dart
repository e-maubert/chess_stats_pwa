import 'dart:convert';

import 'package:http/http.dart' as http;

/// Ce que l'app montre d'un profil chess.com : photo, code pays (ex. 'FR')
/// et nom affiché sur chess.com, chacun null s'il est absent.
class PublicProfile {
  final String? avatarUrl;
  final String? country;
  final String? name;

  const PublicProfile({this.avatarUrl, this.country, this.name});
}

/// Profil public d'un joueur (photo, pays, nom) lu sur chess.com, gardé en
/// mémoire le temps de la session. null si le profil n'a pas pu être lu :
/// l'affichage se rabat alors sur l'initiale du pseudo, sans drapeau.
class PlayerAvatarService {
  static const String baseUrl = 'https://api.chess.com/pub/player';

  final http.Client _client;
  final Map<String, Future<PublicProfile?>> _cache = {};

  PlayerAvatarService({http.Client? client}) : _client = client ?? http.Client();

  Future<PublicProfile?> profile(String username) =>
      _cache.putIfAbsent(username.toLowerCase(), () => _fetch(username.toLowerCase()));

  Future<String?> avatarUrl(String username) async => (await profile(username))?.avatarUrl;

  Future<PublicProfile?> _fetch(String username) async {
    try {
      final response = await _client.get(Uri.parse('$baseUrl/${Uri.encodeComponent(username)}'));
      if (response.statusCode != 200) return null;
      return parseProfile(response.body);
    } catch (_) {
      return null;
    }
  }

  /// Photo d'un profil chess.com (JSON) ; null si absente ou illisible.
  static String? parseAvatar(String body) => parseProfile(body)?.avatarUrl;

  /// Photo, pays et nom d'un profil chess.com (JSON) ; null s'il est illisible.
  /// Le pays est donné par une adresse (…/pub/country/FR) : on en garde le
  /// code.
  static PublicProfile? parseProfile(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final avatar = json['avatar'];
      final country = json['country'];
      final name = json['name'];
      final code = country is String ? Uri.tryParse(country)?.pathSegments.lastOrNull : null;
      return PublicProfile(
        avatarUrl: avatar is String && avatar.startsWith('https://') ? avatar : null,
        country: code != null && RegExp(r'^[A-Za-z]{2}$').hasMatch(code) ? code.toUpperCase() : null,
        name: name is String && name.trim().isNotEmpty ? name.trim() : null,
      );
    } catch (_) {
      return null;
    }
  }
}
