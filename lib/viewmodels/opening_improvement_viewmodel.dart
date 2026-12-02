import 'package:flutter/foundation.dart';

import '../models/country_game.dart';
import '../services/chess_engine.dart';
import '../services/fallback_evaluator.dart';
import '../services/improvement_scope_service.dart';
import '../services/opening_filter_service.dart';
import '../services/opening_improvement_service.dart';
import '../services/position_evaluator.dart';

/// Résultat pour une couleur : ouverture la plus jouée et coup à corriger
/// (null si aucun : ouverture solide, ou trop peu de parties).
class ColorImprovement {
  final ColorOpening opening;
  final OpeningMistake? mistake;

  const ColorImprovement(this.opening, this.mistake);

  /// Trop peu de parties pour repérer un coup rejoué.
  bool get notEnoughGames => opening.games.length < OpeningImprovementService.minRepeats;
}

/// Carte « Améliorer son ouverture » : analyse, sur les parties classées des
/// 3 derniers mois, de l'ouverture la plus jouée avec chaque couleur.
/// Les filtres cadence, couleur et ouverture de la page s'appliquent (voir
/// [ImprovementScopeService]) : sans cadence choisie, la plus jouée ; avec
/// une ouverture choisie, toutes les parties de cette famille.
class OpeningImprovementViewModel extends ChangeNotifier {
  /// Lichess, puis le moteur local en secours.
  late final FallbackEvaluator _evaluator;
  final ChessEngine Function() _engineFactory;
  ChessEngine? _engine;
  final DateTime Function() _now;
  final Future<void> Function(Duration) _wait;

  OpeningImprovementViewModel(
    PositionEvaluator lichess, {
    ChessEngine Function()? engineFactory,
    DateTime Function()? clock,
    Future<void> Function(Duration)? wait,
  })  : _engineFactory = engineFactory ?? _defaultEngine,
        _now = clock ?? DateTime.now,
        _wait = wait ?? ((delay) => Future<void>.delayed(delay)) {
    _evaluator = FallbackEvaluator(lichess, (fen) => (_engine ??= _engineFactory()).analyse(fen));
  }

  /// Moteur local de secours : peu de positions à évaluer, donc plus de
  /// temps par position que pour la qualité des coups (évaluations plus
  /// proches de celles de Lichess).
  static ChessEngine _defaultEngine() => ChessEngine(moveTime: const Duration(milliseconds: 500), maxDepth: 22);

  /// Pauses acceptées quand le service limite les demandes, avant
  /// d'abandonner.
  static const int maxPauses = 3;

  /// Pause par défaut si le service ne dit pas jusqu'à quand attendre.
  static const Duration defaultPause = Duration(minutes: 1);

  /// Attente avant de relancer l'analyse après un changement de filtre :
  /// plusieurs filtres changés de suite ne lancent qu'une analyse.
  static const Duration filterDelay = Duration(milliseconds: 600);

  List<CountryGame>? _source;
  ({String? timeClass, String? color, String? opening})? _filters;
  String? _color;
  int _run = 0;
  bool _disposed = false;

  bool _loading = false;
  bool _failed = false;
  bool _rateLimited = false;
  DateTime? _pausedUntil;
  String? _timeClass;
  ColorImprovement? _white;
  ColorImprovement? _black;

  /// Avancement de l'analyse (0 à 1).
  final ValueNotifier<double> progress = ValueNotifier(0);

  /// Analyse en cours, ou pas encore lancée.
  bool get loading => _loading || _source == null;

  /// Analyse interrompue (service d'évaluation indisponible).
  bool get failed => _failed;

  /// Échec dû à la limite de demandes du service (après [maxPauses]
  /// pauses).
  bool get rateLimited => _rateLimited;

  /// Analyse en pause jusqu'à cette heure : le service limite les
  /// demandes ; elle reprend toute seule. null sinon.
  DateTime? get pausedUntil => _pausedUntil;

  /// Le moteur local a remplacé Lichess pour au moins une position.
  bool get usedLocalEngine => _evaluator.localCount > 0;

  /// Cadence analysée ; null sans partie classée sur la période.
  String? get timeClass => _timeClass;
  ColorImprovement? get white => _white;
  ColorImprovement? get black => _black;

  /// Couleur choisie dans les filtres (null = les deux) : seule celle-ci
  /// est analysée et affichée.
  String? get color => _color;

  /// Lance l'analyse de [games] (toutes les parties chargées du joueur) pour
  /// les filtres [timeClass], [color] et [opening] de la page, sauf si c'est
  /// déjà celle en cours ou faite. Après un changement de filtre, attend
  /// [filterDelay] avant de lancer.
  void analyze(List<CountryGame> games, DateTime now, {String? timeClass, String? color, String? opening}) {
    final filters = (timeClass: timeClass, color: color, opening: opening);
    if (identical(games, _source) && filters == _filters && !_failed) return;
    final delayed = _source != null && filters != _filters;
    _source = games;
    _filters = filters;
    _start(games, now, delayed: delayed);
  }

  /// Relance après un échec.
  void retry(DateTime now) {
    final games = _source;
    if (games != null) _start(games, now);
  }

  Future<void> _start(List<CountryGame> games, DateTime now, {bool delayed = false}) async {
    final run = ++_run;
    final filters = _filters;
    final scope = ImprovementScopeService.select(
      games,
      now,
      timeClass: filters?.timeClass,
      color: filters?.color,
      opening: filters?.opening,
    );
    _timeClass = scope.timeClass;
    _color = scope.color;
    _white = _black = null;
    _failed = false;
    _rateLimited = false;
    _pausedUntil = null;
    _loading = _timeClass != null;
    progress.value = 0;
    _notify();
    if (_timeClass == null) return;

    ColorOpening? openingFor(bool white) {
      if (scope.color != null && (scope.color == 'white') != white) return null;
      final family = scope.opening;
      return family == null || family == OpeningFilterService.others
          ? OpeningImprovementService.mainOpening(scope.games, white: white)
          : OpeningImprovementService.familyOpening(scope.games, family, white: white);
    }

    final openings = [openingFor(true), openingFor(false)];
    // Laisse d'abord l'interface afficher le chargement (et, après un
    // changement de filtre, le temps d'en changer un autre), puis calcule
    // les positions par petits lots (sans geler la page).
    await Future<void>.delayed(delayed ? filterDelay : Duration.zero);
    if (run != _run || _disposed) return;
    final candidates = <List<OpeningCandidate>>[];
    for (final o in openings) {
      candidates.add(o == null
          ? const <OpeningCandidate>[]
          : await OpeningImprovementService.candidatesAsync(o.games, white: o.white));
      if (run != _run || _disposed) return;
    }
    final total = candidates[0].length + candidates[1].length;
    final evaluator = _PatientEvaluator(this, run);
    try {
      final results = <ColorImprovement?>[];
      var done = 0;
      for (final (index, opening) in openings.indexed) {
        if (opening == null) {
          results.add(null);
          continue;
        }
        final mistake = await OpeningImprovementService.findMistake(
          candidates[index],
          white: opening.white,
          evaluator: evaluator,
          onProgress: (value) {
            if (run == _run && !_disposed && total > 0)
              progress.value = (done + value * candidates[index].length) / total;
          },
        );
        done += candidates[index].length;
        results.add(ColorImprovement(opening, mistake));
      }
      if (run != _run) return;
      _white = results[0];
      _black = results[1];
    } on _Cancelled {
      return;
    } on EvaluationRateLimited {
      if (run != _run) return;
      _failed = _rateLimited = true;
    } on Object {
      if (run != _run) return;
      _failed = true;
    }
    _pausedUntil = null;
    _loading = false;
    _notify();
  }

  /// Pause de l'analyse [run] jusqu'à [until] (service saturé) ; lève
  /// [_Cancelled] si elle a été relancée ou l'écran fermé entre-temps.
  Future<void> _pause(DateTime? until, int run) async {
    final now = _now();
    var end = until ?? now.add(defaultPause);
    if (!end.isAfter(now)) end = now.add(const Duration(seconds: 1));
    _pausedUntil = end;
    _notify();
    await _wait(end.difference(now));
    if (run != _run || _disposed) throw const _Cancelled();
    _pausedUntil = null;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _engine?.dispose();
    progress.dispose();
    super.dispose();
  }
}

/// Analyse abandonnée (relancée ou écran fermé) pendant une pause.
class _Cancelled implements Exception {
  const _Cancelled();
}

/// Évaluations d'une analyse : si le service limite les demandes, attend
/// la fin de la pause puis redemande (au plus
/// [OpeningImprovementViewModel.maxPauses] pauses par analyse).
class _PatientEvaluator implements PositionEvaluator {
  final OpeningImprovementViewModel _viewModel;
  final int _run;
  int _pauses = 0;

  _PatientEvaluator(this._viewModel, this._run);

  @override
  Future<PositionEval?> evaluate(String fen) async {
    while (true) {
      try {
        return await _viewModel._evaluator.evaluate(fen);
      } on EvaluationRateLimited catch (e) {
        if (_pauses++ >= OpeningImprovementViewModel.maxPauses) rethrow;
        await _viewModel._pause(e.until, _run);
      }
    }
  }
}
