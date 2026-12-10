import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/country_game.dart';
import '../models/game_phase_summary.dart';
import '../services/game_phase_service.dart';
import '../services/game_repository.dart';
import '../services/game_storage_policy.dart';
import '../services/player_avatar_service.dart';
import '../services/scouting_service.dart';

/// Page « Comment battre ce joueur » : affiche tout de suite le rapport sur
/// les parties reçues, puis les met à jour en arrière-plan si elles
/// viennent du stockage local (comme le bilan du mois). Les phases des
/// parties analysées (diapos phase et gestion du temps) sont calculées
/// ensuite, par tranches, et enregistrées.
class ScoutingViewModel extends ChangeNotifier {
  final GameRepository _repository;
  final String username;

  /// Cadence choisie (adresse `/<pseudo>/scout/<cadence>`) ; null = la plus
  /// jouée.
  final String? timeClass;

  List<CountryGame> _games;
  bool _upToDate;
  bool _disposed = false;

  ScoutingViewModel(
    this._repository,
    this.username, {
    required List<CountryGame> games,
    bool upToDate = false,
    this.timeClass,
    this.spinTimeClass = true,
    Future<PublicProfile?> Function(String username)? loadProfile,
  })  : _games = games,
        _upToDate = upToDate {
    _repository.markViewed(username);
    if (!upToDate) _update();
    if (loadProfile != null) _loadAvatar(loadProfile);
  }

  /// Roulette sur la cadence analysée (1re diapo) : à l'arrivée seulement,
  /// pas quand on vient de choisir soi-même une autre cadence.
  final bool spinTimeClass;

  ScoutingReport? _firstReport;

  /// La roulette tourne seulement sur le premier rapport : une mise à jour
  /// des parties en arrière-plan ne la relance pas.
  bool get spinsTimeClass {
    final report = this.report;
    _firstReport ??= report;
    return spinTimeClass && identical(report, _firstReport);
  }

  String? _avatarUrl;

  /// Photo de profil du joueur, null tant qu'elle n'est pas connue (ou s'il
  /// n'en a pas).
  String? get avatarUrl => _avatarUrl;

  Future<void> _loadAvatar(Future<PublicProfile?> Function(String) load) async {
    final profile = await load(username);
    if (profile?.avatarUrl == null || _disposed) return;
    _avatarUrl = profile!.avatarUrl;
    notifyListeners();
  }

  List<CountryGame> get games => _games;

  bool get upToDate => _upToDate;

  ScoutingReport? _report;
  List<CountryGame>? _reportSource;

  /// Rapport sur les parties actuelles ; null sans partie exploitable.
  ScoutingReport? get report {
    if (!identical(_reportSource, _games)) {
      _reportSource = _games;
      _report = ScoutingService.build(_games, _repository.now, timeClass: timeClass);
      _choosable = ScoutingService.choosableTimeClasses(_games, _repository.now);
    }
    return _report;
  }

  List<String> _choosable = const [];

  /// Cadences qu'on peut choisir d'analyser (assez de parties).
  List<String> get choosableTimeClasses {
    report;
    return _choosable;
  }

  /// Phases calculées (identité de la partie → résumé ; null si ses coups
  /// sont illisibles).
  final Map<String, GamePhaseSummary?> _phases = {};
  bool _analyzing = false;

  /// Avancement du calcul des phases, de 0 à 1.
  final ValueNotifier<double> phaseProgress = ValueNotifier(0);

  /// Parties analysées avec leurs phases ; null pendant le calcul (lancé au
  /// premier appel).
  List<CountryGame>? get analyzedWithPhases {
    final report = this.report;
    if (report == null) return null;
    final games = GamePhaseService.withPhases(report.analyzed, _phases);
    if (games == null) scheduleMicrotask(_analyzePhases);
    return games;
  }

  /// Phase de fin de partie et gestion du temps ; null pendant le calcul
  /// des phases ou s'il y a trop peu de parties.
  PhaseInsight? get phaseInsight {
    final games = analyzedWithPhases;
    return games == null ? null : ScoutingService.phases(games);
  }

  TimeInsight? get timeInsight {
    final games = analyzedWithPhases;
    return games == null ? null : ScoutingService.time(games);
  }

  bool get phasesReady => analyzedWithPhases != null;

  /// Position de la diapo la plus loin atteinte : une diapo sans
  /// conclusion connue après le calcul des phases n'est retirée que si on
  /// ne l'a pas encore vue (pas de décalage de la diapo affichée).
  int get furthestSlide => _furthestSlide;
  int _furthestSlide = 0;

  void slideReached(int index) {
    if (index > _furthestSlide) _furthestSlide = index;
  }

  /// Rejoue les parties analysées par tranches de 12 ms (l'affichage reste
  /// fluide), puis enregistre les phases trouvées.
  Future<void> _analyzePhases() async {
    if (_analyzing || _disposed) return;
    _analyzing = true;
    try {
      while (!_disposed) {
        final report = this.report;
        if (report == null) break;
        final pending = GamePhaseService.pending(report.analyzed, _phases);
        if (pending.isEmpty) break;
        final found = <String, GamePhaseSummary?>{};
        final watch = Stopwatch()..start();
        for (final (index, game) in pending.indexed) {
          GamePhaseSummary? summary;
          try {
            summary = GamePhaseService.summarize(game);
          } catch (error) {
            debugPrint('Phases non calculées pour ${game.url} : $error');
          }
          found[GameStoragePolicy.identity(game)] = summary;
          if (watch.elapsed >= const Duration(milliseconds: 12)) {
            phaseProgress.value = (index + 1) / pending.length;
            await Future<void>.delayed(Duration.zero);
            if (_disposed) return;
            watch.reset();
          }
        }
        _phases.addAll(found);
        phaseProgress.value = 1;
        if (!_disposed) notifyListeners();
        await _repository.savePhases(username, found);
      }
    } finally {
      _analyzing = false;
    }
  }

  Future<void> _update() async {
    try {
      _games = await _repository.updateGames(username);
      _upToDate = true;
      if (!_disposed) notifyListeners();
    } catch (error) {
      debugPrint('Mise à jour des parties impossible : $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    phaseProgress.dispose();
    super.dispose();
  }
}
