import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:chess_stats_pwa/models/opening_family.dart';
import 'package:chess_stats_pwa/services/eco_service.dart';
import 'package:chess_stats_pwa/services/opening_name_service.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('familles ECO : plus de « pion dame » pour les défenses indiennes', () {
    expect(EcoService.familyOf('B43'), 'Sicilian-Defense');
    expect(EcoService.familyOf('C65'), 'Ruy-Lopez');
    expect(EcoService.familyOf('E32'), 'Nimzo-Indian');
    expect(EcoService.familyOf('E97'), 'Kings-Indian');
    expect(EcoService.familyOf('D85'), 'Grunfeld-Defense');
    expect(EcoService.familyOf('A45'), 'Indian-Game');
    expect(EcoService.familyOf('D15'), 'Slav-Defense');
    expect(EcoService.familyOf('A07'), 'Kings-Indian-Attack');
    expect(EcoService.familyOf('D02'), 'Queens-Pawn');
    // Bornes des plages.
    expect(EcoService.familyOf('B19'), 'Caro-Kann');
    expect(EcoService.familyOf('B20'), 'Sicilian-Defense');
    expect(EcoService.familyOf('E99'), 'Kings-Indian');
  });

  test('1.d4 d5 devenu partie indienne par transposition : pion dame', () {
    String family(String moves, [String from = 'Indian-Game']) => EcoService.correctTransposition(from, moves.split(' '));
    expect(family('d4 d5 Bf4 Nf6 Nf3 e6 e3'), 'Queens-Pawn');
    expect(family('d4 e6 Nf3 d5 g3 Nf6'), 'Queens-Pawn');
    // ...Nf6 d'abord : vraie partie indienne, même si ...d5 suit.
    expect(family('d4 Nf6 Bf4 d5'), 'Indian-Game');
    expect(family('e3 c5 d4 cxd4 exd4 Nf6'), 'Indian-Game');
    // Les autres familles ne changent pas, ni une partie sans coups connus.
    expect(family('d4 d5 c4 c6', 'Slav-Defense'), 'Slav-Defense');
    expect(EcoService.correctTransposition('Indian-Game', null), 'Indian-Game');
  });

  test('code invalide : ouverture inconnue', () {
    expect(EcoService.familyOf('F00'), EcoService.unknown);
    expect(EcoService.familyOf(''), EcoService.unknown);
  });

  test('chaque code A00 à E99 a une famille traduite en français', () {
    final fr = lookupAppLocalizations(const Locale('fr'));
    for (final letter in ['A', 'B', 'C', 'D', 'E']) {
      for (var n = 0; n < 100; n++) {
        final code = '$letter${n.toString().padLeft(2, '0')}';
        final family = EcoService.familyOf(code);
        expect(family, isNot(EcoService.unknown), reason: code);
        expect(OpeningFamily.getFamilyName(family), family, reason: '$code : famille tronquée');
        expect(
          fr.openingFamilyName(OpeningNameService.key(family), OpeningNameService.fallback(family)),
          isNot(OpeningNameService.fallback(family)),
          reason: '$family ($code) non traduite',
        );
      }
    }
  });

  test("l'attaque indienne du roi reste distincte de l'indienne du roi", () {
    expect(OpeningFamily.getFamilyName('Kings-Indian-Attack-Double-Fianchetto'), 'Kings-Indian-Attack');
    expect(OpeningFamily.getFamilyName('Kings-Indian-Defense-Normal'), 'Kings-Indian');
  });
}
