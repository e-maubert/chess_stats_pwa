import 'package:chess_stats_pwa/services/player_avatar_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('profil chess.com : photo et code pays', () {
    final profile = PlayerAvatarService.parseProfile(
        '{"avatar": "https://images.chesscomfiles.com/a.png", "country": "https://api.chess.com/pub/country/US"}')!;
    expect(profile.avatarUrl, 'https://images.chesscomfiles.com/a.png');
    expect(profile.country, 'US');
  });

  test('profil chess.com : champs absents ou invalides ignorés', () {
    final profile = PlayerAvatarService.parseProfile('{"avatar": "http://x/a.png", "country": "nope"}')!;
    expect(profile.avatarUrl, isNull);
    expect(profile.country, isNull);
    expect(PlayerAvatarService.parseProfile('pas du json'), isNull);
  });
}
