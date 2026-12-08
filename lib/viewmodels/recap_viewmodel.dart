import 'package:flutter/foundation.dart';

import '../models/country_game.dart';
import '../models/stats_period.dart';
import '../services/game_repository.dart';
import '../services/player_avatar_service.dart';
import '../services/recap_service.dart';
import '../services/stats_period_service.dart';

/// Page du bilan, entre la recherche et les stats : affiche tout de suite
/// les parties reçues de la recherche, puis les met à jour en arrière-plan
/// si elles viennent du stockage local.
class RecapViewModel extends ChangeNotifier {
  /// Période du bilan : le dernier mois (30 jours), la plus parlante.
  static const StatsPeriod period = StatsPeriod.oneMonth;

  final GameRepository _repository;
  final String username;

  List<CountryGame> _games;
  bool _upToDate;
  bool _disposed = false;

  RecapViewModel(
    this._repository,
    this.username, {
    required List<CountryGame> games,
    bool upToDate = false,
    Future<PublicProfile?> Function(String username)? loadProfile,
  })  : _games = games,
        _upToDate = upToDate,
        _loadProfileOf = loadProfile {
    _repository.markViewed(username);
    if (!upToDate) _update();
    if (loadProfile != null) _loadAvatar(loadProfile);
  }

  final Future<PublicProfile?> Function(String username)? _loadProfileOf;

  /// Profils des adversaires déjà demandés (pseudo en minuscules → profil).
  final Map<String, PublicProfile?> _opponentProfiles = {};

  /// Profil de l'adversaire [opponent] (photo, pays ; ex. la plus belle
  /// victoire) : null tant qu'il n'est pas connu ; la demande est lancée au
  /// premier appel.
  PublicProfile? opponentProfile(String opponent) {
    final key = opponent.toLowerCase();
    final load = _loadProfileOf;
    if (load != null && !_opponentProfiles.containsKey(key)) {
      _opponentProfiles[key] = null;
      load(opponent).then((profile) {
        if (profile == null || _disposed) return;
        _opponentProfiles[key] = profile;
        notifyListeners();
      });
    }
    return _opponentProfiles[key];
  }

  PublicProfile? _profile;

  /// Photo de profil du joueur, null tant qu'elle n'est pas connue (ou s'il
  /// n'en a pas).
  String? get avatarUrl => _profile?.avatarUrl;

  /// Code pays du joueur (ex. 'FR'), null tant qu'il n'est pas connu.
  String? get country => _profile?.country;

  Future<void> _loadAvatar(Future<PublicProfile?> Function(String) load) async {
    final profile = await load(username);
    if (profile == null || _disposed) return;
    _profile = profile;
    notifyListeners();
  }

  /// Toutes les parties du joueur (transmises ensuite à la page des stats).
  List<CountryGame> get games => _games;

  /// Les parties ont été téléchargées : la page des stats n'a pas besoin de
  /// les mettre à jour en s'ouvrant.
  bool get upToDate => _upToDate;

  PlayerRecap? _recap;
  List<CountryGame>? _recapSource;

  /// Bilan des parties classées des [period] derniers jours (toutes s'il
  /// n'y en a aucune de classée) ; null sans partie.
  PlayerRecap? get recap {
    if (!identical(_recapSource, _games)) {
      _recapSource = _games;
      final now = _repository.now;
      _recap = RecapService.build(
        StatsPeriodService.preferRated(StatsPeriodService.filter(_games, period, now)),
        today: now.toLocal(),
      );
    }
    return _recap;
  }

  Future<void> _update() async {
    try {
      _games = await _repository.updateGames(username);
      _upToDate = true;
      if (!_disposed) notifyListeners();
    } catch (error) {
      // Le bilan reste celui des parties stockées ; la page des stats
      // retentera la mise à jour.
      debugPrint('Mise à jour du bilan impossible : $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
