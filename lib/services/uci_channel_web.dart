import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import 'chess_engine.dart';

/// Fichier du moteur, relatif à l'adresse de base de l'app (`<base href>`).
const String _enginePath = 'stockfish/stockfish-19-lite-single.js';

UciChannel openStockfish() => _WorkerChannel(Uri.parse(web.document.baseURI).resolve(_enginePath).toString());

/// Moteur dans un Web Worker : commandes par `postMessage`, une ligne de
/// sortie par message.
class _WorkerChannel implements UciChannel {
  final web.Worker _worker;
  final StreamController<String> _lines = StreamController.broadcast();

  _WorkerChannel(String url) : _worker = web.Worker(url.toJS) {
    _worker.onmessage = ((web.MessageEvent event) {
      final data = event.data.dartify();
      if (data is String) _lines.add(data);
    }).toJS;
  }

  @override
  Stream<String> get lines => _lines.stream;

  @override
  void send(String command) => _worker.postMessage(command.toJS);

  @override
  void close() {
    _worker.terminate();
    _lines.close();
  }
}
