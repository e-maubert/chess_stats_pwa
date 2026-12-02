import 'dart:convert';

import 'package:http/http.dart' as http;

import 'eval_store.dart';

/// Évaluation d'une position par un moteur.
class PositionEval {
  /// Avantage en centipions du point de vue des blancs (mat = ±[mateCp]).
  final int cp;

  /// Meilleur coup en notation UCI (ex. `e2e4`, roque noté `e1h1` ou
  /// `e1g1`), null si inconnu.
  final String? bestUci;

  const PositionEval(this.cp, this.bestUci);

  /// Valeur donnée à un mat, et plafond des évaluations.
  static const int mateCp = 1000;
}

/// Trop de demandes envoyées au service d'évaluation : réessayer après
/// [until] (inconnu : dans une minute).
class EvaluationRateLimited implements Exception {
  final DateTime? until;

  const EvaluationRateLimited([this.until]);
}

/// Service d'évaluation en erreur (autre qu'une limite de demandes).
class EvaluationUnavailable implements Exception {
  final int statusCode;

  const EvaluationUnavailable(this.statusCode);
}

/// Source d'évaluations de positions (remplaçable dans les tests).
abstract class PositionEvaluator {
  /// Évaluation de la position [fen] ; null si elle est inconnue. Lève
  /// [EvaluationRateLimited] si le service demande d'attendre.
  Future<PositionEval?> evaluate(String fen);
}

/// Évaluations déjà calculées par Lichess (base « cloud », gratuite, sans
/// compte), une demande à la fois comme le demande leur API. Les réponses
/// sont gardées pour la session et, avec [EvalStore], dans le stockage
/// local (visites suivantes quasi instantanées).
///
/// Lichess limite le nombre de demandes par adresse IP (réponse 429) et
/// demande alors d'attendre une minute entière : pendant cette pause, plus
/// aucune demande n'est envoyée (chacune prolongerait le blocage) et les
/// positions non gardées lèvent aussitôt [EvaluationRateLimited].
class CloudEvalService implements PositionEvaluator {
  /// Pause après une réponse 429 (consigne de l'API Lichess). Le navigateur
  /// ne laisse pas lire l'en-tête `Retry-After` (non exposé par Lichess).
  static const Duration rateLimitPause = Duration(minutes: 1);

  final http.Client _client;
  final EvalStore? _store;
  final DateTime Function() _now;
  final Map<String, PositionEval?> _cache = {};
  Future<void> _queue = Future.value();
  DateTime? _pausedUntil;

  CloudEvalService({http.Client? client, EvalStore? store, DateTime Function()? now})
      : _client = client ?? http.Client(),
        _store = store,
        _now = now ?? DateTime.now;

  /// Fin de la pause en cours après une réponse 429 ; null sans pause.
  DateTime? get pausedUntil {
    final until = _pausedUntil;
    return until != null && _now().isBefore(until) ? until : null;
  }

  @override
  Future<PositionEval?> evaluate(String fen) async {
    if (_cache.containsKey(fen)) return _cache[fen];
    // Évaluation gardée : sans passer par la file d'attente des demandes.
    final stored = await _store?.get(fen);
    if (stored != null) return _cache[fen] = stored;
    final paused = pausedUntil;
    if (paused != null) throw EvaluationRateLimited(paused);
    // File d'attente : une seule demande en cours.
    final result = _queue.then((_) => _fetch(fen));
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<PositionEval?> _fetch(String fen) async {
    if (_cache.containsKey(fen)) return _cache[fen];
    // Pause commencée pendant l'attente dans la file.
    final paused = pausedUntil;
    if (paused != null) throw EvaluationRateLimited(paused);
    final response = await _client.get(Uri.https('lichess.org', '/api/cloud-eval', {'fen': fen}));
    if (response.statusCode == 429) {
      final until = _now().add(_retryAfter(response) ?? rateLimitPause);
      _pausedUntil = until;
      throw EvaluationRateLimited(until);
    }
    // Erreur du service : pas gardée comme « position inconnue ».
    if (response.statusCode != 200 && response.statusCode != 404) {
      throw EvaluationUnavailable(response.statusCode);
    }
    final eval = response.statusCode == 200 ? parse(response.body) : null;
    _cache[fen] = eval;
    // Position inconnue de Lichess : pas gardée (elle pourra l'être plus
    // tard).
    if (eval != null) await _store?.put(fen, eval);
    return eval;
  }

  /// Délai `Retry-After` en secondes, s'il est lisible (hors navigateur).
  static Duration? _retryAfter(http.Response response) {
    final seconds = int.tryParse(response.headers['retry-after'] ?? '');
    return seconds == null || seconds <= 0 ? null : Duration(seconds: seconds);
  }

  /// Réponse de `/api/cloud-eval` → évaluation de la première variante.
  static PositionEval? parse(String body) {
    final pvs = json.decode(body)['pvs'] as List<dynamic>?;
    if (pvs == null || pvs.isEmpty) return null;
    final pv = pvs.first as Map<String, dynamic>;
    final mate = pv['mate'] as int?;
    final cp = mate != null
        ? (mate > 0 ? PositionEval.mateCp : -PositionEval.mateCp)
        : ((pv['cp'] as num?)?.toInt() ?? 0).clamp(-PositionEval.mateCp, PositionEval.mateCp);
    final moves = (pv['moves'] as String?)?.split(' ');
    return PositionEval(cp, moves == null || moves.first.isEmpty ? null : moves.first);
  }
}
