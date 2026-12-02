import 'package:flutter/foundation.dart';

import '../models/country_game.dart';
import '../models/stats_period.dart';
import '../services/chess_engine.dart';
import '../services/fallback_evaluator.dart';
import '../services/opening_improvement_service.dart';
import '../services/position_evaluator.dart';
import '../services/stats_period_service.dart';

/// Résultat pour une couleur : ouverture la plus jouée et coup à corriger
/// (null si aucun : ouverture solide, ou trop peu de parties).
class ColorImprovement {
  final ColorOpening opening;
  final OpeningMistake? mistake;

  const ColorImprovement(this.opening, this.mistake);

  /// Trop peu de parties pour repérer un coup rejoué.
  bool get notEnoughGames => opening.games.length < OpeningImprovementService.minRepeats;
}

/// Carte « Améliorer son ouverture » : analyse, sur la période la plus
/// longue et les parties classées de la cadence la plus jouée, de
/// l'ouverture la plus jouée avec chaque couleur. Les filtres de la page ne
/// s'appliquent pas (encore).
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

  /// Période analysée.
  static const StatsPeriod period = StatsPeriod.threeMonths;

  List<CountryGame>? _source;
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

  /// Lance l'analyse de [games] (toutes les parties chargées du joueur), sauf
  /// si ce sont déjà celles analysées.
  void analyze(List<CountryGame> games, DateTime now) {
    if (identical(games, _source) && !_failed) return;
    _source = games;
    _start(games, now);
  }

  /// Relance après un échec.
  void retry(DateTime now) {
    final games = _source;
    if (games != null) _start(games, now);
  }

  Future<void> _start(List<CountryGame> games, DateTime now) async {
    final run = ++_run;
    final inPeriod = StatsPeriodService.filter(games, period, now, ratedOnly: true);
    _timeClass = OpeningImprovementService.mainTimeClass(inPeriod);
    _white = _black = null;
    _failed = false;
    _rateLimited = false;
    _pausedUntil = null;
    _loading = _timeClass != null;
    progress.value = 0;
    _notify();
    if (_timeClass == null) return;

    final inClass = [
      for (final g in inPeriod)
        if (g.timeClass == _timeClass) g
    ];
    final openings = [
      OpeningImprovementService.mainOpening(inClass, white: true),
      OpeningImprovementService.mainOpening(inClass, white: false),
    ];
    // Laisse d'abord l'interface afficher le chargement, puis calcule les
    // positions par petits lots (sans geler la page).
    await Future<void>.delayed(Duration.zero);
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
