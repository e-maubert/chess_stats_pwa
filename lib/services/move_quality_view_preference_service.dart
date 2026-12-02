import 'package:shared_preferences/shared_preferences.dart';

/// Vue de la carte « Qualité des coups » : simple (bons coups, imprécisions
/// et erreurs, gaffes) ou détaillée (les onze qualités).
enum MoveQualityView { simple, detailed }

/// Vue choisie, mémorisée sur l'appareil (préférence d'affichage, comme le
/// thème) ; simple par défaut.
class MoveQualityViewPreferenceService {
  static const String _key = 'move_quality_view';

  Future<MoveQualityView> load() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) == MoveQualityView.detailed.name ? MoveQualityView.detailed : MoveQualityView.simple;
  }

  Future<void> save(MoveQualityView view) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, view.name);
  }
}
