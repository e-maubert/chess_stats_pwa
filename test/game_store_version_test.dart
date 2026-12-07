import 'package:chess_stats_pwa/services/game_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

void main() {
  test('nouvelle version du stockage : parties effacées, joueurs consultés gardés', () async {
    final factory = newDatabaseFactoryMemory();
    // Base d'une version précédente, avec un joueur consulté et un mois.
    final old = await factory.openDatabase(GameStore.defaultName, version: GameStore.schemaVersion - 1);
    await stringMapStoreFactory.store('players').record('alice').put(old, {
      'username': 'Alice',
      'lastViewedAt': DateTime.utc(2026, 12, 1).millisecondsSinceEpoch,
    });
    await stringMapStoreFactory.store('months').record('alice|2026-11').put(old, {
      'player': 'alice',
      'month': '2026-11',
      'fetchedAt': DateTime.utc(2026, 12, 1).millisecondsSinceEpoch,
      'games': <Object>[],
    });
    await old.close();

    final store = GameStore(factory);
    expect([for (final player in await store.players()) player.username], ['Alice']);
    expect(await store.months('alice'), isEmpty);
  });
}
