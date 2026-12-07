import 'dart:async';

import 'move_classification_service.dart';
import 'position_evaluator.dart';
import 'uci_channel_stub.dart' if (dart.library.js_interop) 'uci_channel_web.dart' as platform;

/// Liaison texte avec un moteur d'échecs qui parle UCI.
abstract class UciChannel {
  /// Lignes envoyées par le moteur.
  Stream<String> get lines;
  void send(String command);
  void close();
}

/// Stockfish 19 « lite single » (WebAssembly, dans un Web Worker) : fichiers
/// dans `web/stockfish/`. Lève [UnsupportedError] hors navigateur.
UciChannel openStockfish() => platform.openStockfish();

/// Ligne `info` utile d'une analyse.
typedef UciInfo = ({int multipv, int cp, bool mate, String? move});

/// Le moteur n'a pas répondu à temps (fichier introuvable, plantage…).
class EngineUnavailable implements Exception {
  const EngineUnavailable();
}

/// Analyse de positions par un moteur UCI local, une à la fois : meilleur
/// coup et 2e meilleur coup (`MultiPV 2`), au plus [moveTime] et
/// [maxDepth] par position.
class ChessEngine {
  final UciChannel Function() _open;
  final Duration moveTime;
  final int maxDepth;

  UciChannel? _channel;
  StreamSubscription<String>? _subscription;
  Future<void>? _ready;
  Future<void> _queue = Future.value();

  String? _waitedPrefix;
  Completer<void>? _waited;
  Completer<String?>? _bestMove;
  final Map<int, UciInfo> _lines = {};

  ChessEngine({UciChannel Function()? open, this.moveTime = const Duration(milliseconds: 100), this.maxDepth = 18})
      : _open = open ?? openStockfish;

  /// Moteur et réglages (table partagée `game_evals`) : à changer avec le
  /// moteur, pour ne pas mélanger ses analyses avec celles de l'ancien.
  String get id => 'sf19-lite/${moveTime.inMilliseconds}ms/d$maxDepth';

  /// Analyse de la position [fen] ; null si elle n'a aucun coup légal.
  Future<PositionAnalysis?> analyse(String fen) {
    final result = _queue.then((_) => _analyse(fen));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<PositionAnalysis?> _analyse(String fen) async {
    await (_ready ??= _start());
    final channel = _channel!;
    _lines.clear();
    final bestMove = _bestMove = Completer<String?>();
    channel.send('position fen $fen');
    channel.send('go depth $maxDepth movetime ${moveTime.inMilliseconds}');
    final best = await bestMove.future.timeout(moveTime * 10 + const Duration(seconds: 10), onTimeout: () {
      throw const EngineUnavailable();
    });
    if (best == null) return null;
    final whiteToMove = fen.split(' ').elementAtOrNull(1) != 'b';
    int white(int cp) => whiteToMove ? cp : -cp;
    final first = _lines[1];
    final second = _lines[2];
    return PositionAnalysis(
      white(first?.cp ?? 0),
      mate: first?.mate ?? false,
      bestUci: best,
      secondCp: second == null ? null : white(second.cp),
    );
  }

  Future<void> _start() async {
    final channel = _channel = _open();
    _subscription = channel.lines.listen(_onLine);
    channel.send('uci');
    await _waitFor('uciok');
    channel.send('setoption name MultiPV value 2');
    channel.send('isready');
    await _waitFor('readyok');
  }

  Future<void> _waitFor(String prefix) {
    _waitedPrefix = prefix;
    final waited = _waited = Completer<void>();
    return waited.future.timeout(const Duration(seconds: 30), onTimeout: () => throw const EngineUnavailable());
  }

  void _onLine(String line) {
    final prefix = _waitedPrefix;
    if (prefix != null && line.startsWith(prefix)) {
      _waitedPrefix = null;
      _waited?.complete();
      return;
    }
    if (line.startsWith('info ')) {
      final info = parseInfo(line);
      if (info != null) _lines[info.multipv] = info;
    } else if (line.startsWith('bestmove')) {
      final move = line.split(' ').elementAtOrNull(1);
      final bestMove = _bestMove;
      _bestMove = null;
      if (bestMove != null && !bestMove.isCompleted) bestMove.complete(move == null || move == '(none)' ? null : move);
    }
  }

  /// Ligne `info … multipv 2 score cp -35 … pv e7e5 …` → variante, score
  /// (centipions du point de vue du camp au trait, mat = ±
  /// [PositionEval.mateCp]) et premier coup. null sans score exact.
  static UciInfo? parseInfo(String line) {
    final tokens = line.split(' ');
    var multipv = 1;
    int? cp;
    var mate = false;
    String? move;
    for (var i = 0; i < tokens.length; i++) {
      final next = i + 1 < tokens.length ? tokens[i + 1] : null;
      switch (tokens[i]) {
        case 'multipv':
          multipv = int.tryParse(next ?? '') ?? 1;
        case 'cp':
          final value = int.tryParse(next ?? '');
          if (value != null) {
            cp = value.clamp(-PositionEval.mateCp, PositionEval.mateCp);
            mate = false;
          }
        case 'mate':
          final value = int.tryParse(next ?? '');
          if (value != null) {
            cp = value > 0 ? PositionEval.mateCp : -PositionEval.mateCp;
            mate = true;
          }
        case 'lowerbound' || 'upperbound':
          return null;
        case 'pv':
          move = next;
          i = tokens.length;
      }
    }
    if (cp == null) return null;
    return (multipv: multipv, cp: cp, mate: mate, move: move);
  }

  /// Arrête le moteur (le Web Worker est libéré).
  void dispose() {
    _subscription?.cancel();
    _channel?.close();
    _channel = null;
  }
}
