import 'dart:convert';

import 'package:http/http.dart' as http;

/// Adresse de la photo de profil d'un joueur (champ `avatar` de son profil
/// chess.com), gardée en mémoire le temps de la session. null si le joueur
/// n'en a pas ou si le profil n'a pas pu être lu : l'affichage se rabat
/// alors sur l'initiale du pseudo.
class PlayerAvatarService {
  static const String baseUrl = 'https://api.chess.com/pub/player';

  final http.Client _client;
  final Map<String, Future<String?>> _cache = {};

  PlayerAvatarService({http.Client? client}) : _client = client ?? http.Client();

  Future<String?> avatarUrl(String username) =>
      _cache.putIfAbsent(username.toLowerCase(), () => _fetch(username.toLowerCase()));

  Future<String?> _fetch(String username) async {
    try {
      final response = await _client.get(Uri.parse('$baseUrl/${Uri.encodeComponent(username)}'));
      if (response.statusCode != 200) return null;
      return parseAvatar(response.body);
    } catch (_) {
      return null;
    }
  }

  /// Photo d'un profil chess.com (JSON) ; null si absente ou illisible.
  static String? parseAvatar(String body) {
    try {
      final avatar = (jsonDecode(body) as Map<String, dynamic>)['avatar'];
      return avatar is String && avatar.startsWith('https://') ? avatar : null;
    } catch (_) {
      return null;
    }
  }
}
