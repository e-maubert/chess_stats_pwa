import 'chess_engine.dart';

/// Hors navigateur (tests) : pas de moteur.
UciChannel openStockfish() => throw UnsupportedError('Stockfish is only available in the browser');
