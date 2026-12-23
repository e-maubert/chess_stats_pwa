import 'package:chess_stats_pwa/models/blunder.dart';
import 'package:chess_stats_pwa/models/country_game.dart';
import 'package:chess_stats_pwa/services/blunder_stats_service.dart';
import 'package:chess_stats_pwa/services/improvement_scope_service.dart';
import 'package:chess_stats_pwa/services/player_profile_service.dart';
import 'package:chess_stats_pwa/services/priorities_service.dart';
import 'package:flutter_test/flutter_test.dart';

var _day = 0;

/// [count] parties dont [wins] gagnées, une par jour (pas de série), les
/// défaites au temps pour les [timeouts] premières.
List<CountryGame> _games(int count, int wins,
        {String color = 'black', String opening = 'Caro-Kann', int timeouts = 0, String timeClass = 'blitz'}) =>
    [
      for (var i = 0; i < count; i++)
        CountryGame(
          opponent: 'bob',
          timeClass: timeClass,
          result: i < wins ? 'win' : 'loss',
          lossCause: i < wins ? null : (i - wins < timeouts ? 'timeout' : 'resigned'),
          playerColor: color,
          opening: opening,
          openingMoves: const ['e4', 'c6'],
          endTime: DateTime.utc(2026, 1, 1).add(Duration(days: _day++)),
        ),
    ];

ImprovementScope _scope(List<CountryGame> games, {String? color, String timeClass = 'blitz'}) =>
    (timeClass: timeClass, color: color, opening: null, games: games);

ProfileScores _scores({
  double? conversion,
  int winning = 0,
  double? tactics,
  int chances = 0,
  int blunders = 0,
  int moves = 1000,
}) =>
    ProfileScores(
      {ProfileAxis.conversion: conversion, ProfileAxis.tactics: tactics},
      {ProfileAxis.conversion: winning, ProfileAxis.tactics: chances},
      blunders: blunders,
      playedMoves: moves,
    );

List<PriorityKind> _kinds(List<ImprovementPriority> priorities) => [for (final p in priorities) p.kind];

BlunderStats _blunders(List<BlunderMotif?> motifs) => BlunderStats(30, [
      for (final motif in motifs)
        (
          game: _games(1, 0).single,
          blunder: Blunder(
              fen: 'f', ply: 20, uci: 'e2e4', cost: BlunderCost.other, motif: motif, phase: GamePhase.middlegame),
        ),
    ]);

void main() {
  // Parties équilibrées : aucun défaut dans les résultats.
  List<CountryGame> neutral() => [
        ..._games(15, 8),
        ..._games(14, 7, opening: 'French-Defense'),
      ];

  group('Ouverture', () {
    test('la plus jouée, nettement moins gagnée que les autres de la même couleur', () {
      final games = [
        ..._games(30, 9),
        ..._games(20, 12, opening: 'French-Defense'),
        ..._games(10, 9, color: 'white', opening: 'Ruy-Lopez'),
      ];
      final priority = PrioritiesService.build(_scope(games)).single;
      expect(priority.kind, PriorityKind.opening);
      expect(priority.opening!.opening, 'Caro-Kann');
      expect(priority.opening!.white, isFalse);
      expect(priority.total, 30);
      expect(priority.mine, closeTo(0.3, 1e-9));
      expect(priority.reference, closeTo(0.6, 1e-9));
      expect(priority.cost, closeTo(0.3 * 30 / 60, 1e-9));
    });

    test('rien si l\'écart est faible, si elle est jouée trop peu ou inconnue', () {
      expect(PrioritiesService.build(_scope(neutral())), isEmpty);
      expect(
        PrioritiesService.build(_scope([
          ..._games(9, 0),
          for (final o in ['French-Defense', 'Pirc-Defense']) ..._games(8, 6, opening: o),
        ])),
        isEmpty,
      );
      expect(
        PrioritiesService.build(_scope([
          ..._games(30, 9, opening: 'Unknown-Opening'),
          ..._games(20, 12, opening: 'French-Defense'),
        ])),
        isEmpty,
      );
    });
  });

  group('Temps', () {
    test('selon la cadence : la même part est normale en bullet, pas en blitz', () {
      final blitz = _games(40, 20, timeouts: 8);
      final priority = PrioritiesService.build(_scope(blitz)).single;
      expect(priority.kind, PriorityKind.time);
      expect((priority.timeouts, priority.total), (8, 20));
      expect(PrioritiesService.build(_scope(blitz, timeClass: 'bullet')), isEmpty);
      expect(PrioritiesService.build(_scope(blitz, timeClass: 'daily')), isEmpty);
    });
  });

  group('Après une défaite', () {
    // Paires défaite puis défaite dans l'heure, et victoires isolées.
    final games = [
      for (var i = 0; i < 12; i++)
        for (final minutes in [0, 20])
          CountryGame(
            opponent: 'bob',
            timeClass: 'blitz',
            result: 'loss',
            playerColor: 'white',
            opening: 'Ruy-Lopez',
            endTime: DateTime.utc(2026, 1, 1 + i, 12, minutes),
          ),
      ..._games(30, 30, color: 'white', opening: 'Ruy-Lopez'),
    ];

    test('gagne nettement moins : conseil', () {
      final priority = PrioritiesService.build(_scope(games)).single;
      expect(priority.kind, PriorityKind.afterLoss);
      expect((priority.mine, priority.total), (0, 12));
    });

    test('pas avec une seule couleur (séries incomplètes)', () {
      expect(PrioritiesService.build(_scope(games, color: 'white')), isEmpty);
    });
  });

  group('Analyse Stockfish', () {
    test('conversion, tactique et gaffes, de la plus coûteuse à la moins coûteuse', () {
      final profile = PlayerProfile(
        30,
        _scores(conversion: 50, winning: 20, tactics: 50, chances: 150, blunders: 40),
        _scores(conversion: 80, winning: 20, tactics: 65, chances: 150, blunders: 20),
      );
      final priorities = PrioritiesService.build(_scope(neutral()), profile: profile);
      expect(_kinds(priorities), [PriorityKind.conversion, PriorityKind.blunders, PriorityKind.tactics]);
      expect(priorities[1].mine, closeTo(4, 1e-9));
      expect(priorities[1].motif, isNull);
    });

    test('écarts faibles ou trop peu de cas : rien', () {
      final profile = PlayerProfile(
        30,
        _scores(conversion: 40, winning: 6, tactics: 58, chances: 150, blunders: 21),
        _scores(conversion: 80, winning: 20, tactics: 60, chances: 150, blunders: 20),
      );
      expect(PrioritiesService.build(_scope(neutral()), profile: profile), isEmpty);
    });

    test('un motif de gaffe récurrent suffit, même sans plus de gaffes que les adversaires', () {
      final profile = PlayerProfile(30, _scores(blunders: 10), _scores(blunders: 20));
      final priority = PrioritiesService.build(
        _scope(neutral()),
        profile: profile,
        blunders: _blunders([...List.filled(4, BlunderMotif.fork), ...List.filled(6, null)]),
      ).single;
      expect(priority.kind, PriorityKind.blunders);
      expect(priority.motif, (motif: BlunderMotif.fork, count: 4, blunders: 10));
    });

    test('trop peu de parties analysées : ignorée', () {
      final profile = PlayerProfile(9, _scores(blunders: 40), _scores(blunders: 10));
      expect(PrioritiesService.build(_scope(neutral()), profile: profile), isEmpty);
    });
  });

  test('moins de 10 parties : aucun conseil', () {
    expect(PrioritiesService.build(_scope(_games(9, 0, timeouts: 9))), isEmpty);
  });
}
