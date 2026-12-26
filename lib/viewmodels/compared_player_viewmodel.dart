import 'package:flutter/foundation.dart';

import '../models/country_game.dart';
import '../services/game_repository.dart';
import '../services/improvement_scope_service.dart';
import '../services/monthly_games_source.dart';
import '../services/player_profile_service.dart';
import 'blunder_stats_viewmodel.dart';
import 'move_quality_viewmodel.dart';

/// Joueur choisi dans « Comparer à » : ses parties des mois chargés.
class ComparedPlayer {
  final String username;
  final List<CountryGame> games;

  const ComparedPlayer(this.username, this.games);

  /// Son niveau dans [timeClass] : médiane de ses classements sur 3 mois en
  /// parties classées, comme pour le joueur affiché ; null si inconnu.
  int? rating(String timeClass, DateTime now) => PlayerProfileService.medianRating([
        for (final game in ImprovementScopeService.periodGames(games, now))
          if (game.timeClass == timeClass) game.rating
      ]);
}

/// Base des analyses du joueur comparé [T], faites après celles du joueur
/// affiché [M] : un seul moteur à la fois, et le joueur affiché d'abord.
abstract class ComparedAnalysisViewModel<M extends ChangeNotifier, T extends ChangeNotifier> extends ChangeNotifier {
  final M main;

  /// Analyse du joueur comparé.
  final T analysis;

  ComparedAnalysisViewModel(this.main, this.analysis) {
    analysis.addListener(notifyListeners);
    main.addListener(follow);
    follow();
  }

  /// Lance ou suspend l'analyse du joueur comparé selon l'état de [main].
  @protected
  void follow();

  @override
  void dispose() {
    main.removeListener(follow);
    analysis.removeListener(notifyListeners);
    analysis.dispose();
    super.dispose();
  }
}

/// « Qualité des coups » du joueur comparé : ses dernières parties de la
/// période, dans la cadence du joueur affiché (une seule tranche).
class ComparedMoveQualityViewModel extends ComparedAnalysisViewModel<MoveQualityViewModel, MoveQualityViewModel> {
  ComparedMoveQualityViewModel(super.main, super.analysis);

  @override
  void follow() {
    if (main.running) {
      if (analysis.active) analysis.stop();
    } else if (main.active && main.complete && main.targets.isNotEmpty && !analysis.active) {
      analysis.start();
    }
  }
}

/// « Ton profil » du joueur comparé : ses dernières parties classées sur 3
/// mois, dans la cadence analysée du joueur affiché.
class ComparedProfileViewModel extends ComparedAnalysisViewModel<BlunderStatsViewModel, BlunderStatsViewModel> {
  bool _started = false;

  ComparedProfileViewModel(super.main, super.analysis);

  @override
  void follow() {
    if (_started || main.running || !main.complete || main.targets.isEmpty) return;
    _started = true;
    analysis.start();
  }
}

/// Pourquoi le joueur cherché ne peut pas être comparé.
enum ComparedPlayerError {
  /// Aucun compte chess.com à ce nom.
  notFound,

  /// Aucune partie sur les mois chargés.
  noGames,

  /// C'est le joueur affiché.
  samePlayer,

  /// chess.com injoignable.
  unavailable,
}

/// Recherche du joueur à comparer, d'après son pseudo chess.com. Il n'est
/// pas noté comme « consulté » : ses parties sont purgées au prochain
/// lancement, sauf s'il l'est déjà.
class ComparedPlayerSearch {
  static final RegExp _username = RegExp(r'^[A-Za-z0-9_-]{2,30}$');

  /// Le joueur trouvé, ou la raison de l'échec (un seul des deux).
  static Future<(ComparedPlayer?, ComparedPlayerError?)> find(
    GameRepository repository,
    String username, {
    required String current,
  }) async {
    if (!_username.hasMatch(username)) return (null, ComparedPlayerError.notFound);
    if (username.toLowerCase() == current.trim().toLowerCase()) return (null, ComparedPlayerError.samePlayer);
    try {
      final games = await repository.updateGames(username);
      return games.isEmpty ? (null, ComparedPlayerError.noGames) : (ComparedPlayer(username, games), null);
    } on PlayerNotFoundException {
      return (null, ComparedPlayerError.notFound);
    } catch (error) {
      debugPrint('Joueur à comparer indisponible : $error');
      return (null, ComparedPlayerError.unavailable);
    }
  }
}
