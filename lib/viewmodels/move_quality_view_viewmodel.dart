import 'package:flutter/foundation.dart';

import '../services/move_quality_view_preference_service.dart';

/// Vue affichée par la carte « Qualité des coups » : simple au départ, puis
/// celle mémorisée dès qu'elle est lue ; chaque choix est mémorisé.
class MoveQualityViewViewModel extends ChangeNotifier {
  final MoveQualityViewPreferenceService _preferences;
  MoveQualityView _view = MoveQualityView.simple;
  bool _chosen = false;
  bool _disposed = false;

  MoveQualityViewViewModel([MoveQualityViewPreferenceService? preferences])
      : _preferences = preferences ?? MoveQualityViewPreferenceService() {
    _load();
  }

  MoveQualityView get view => _view;

  Future<void> _load() async {
    final saved = await _preferences.load();
    // Un choix fait pendant la lecture l'emporte.
    if (_disposed || _chosen || saved == _view) return;
    _view = saved;
    notifyListeners();
  }

  void select(MoveQualityView view) {
    _chosen = true;
    if (view == _view) return;
    _view = view;
    notifyListeners();
    _preferences.save(view);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
