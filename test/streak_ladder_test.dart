import 'package:chess_stats_pwa/widgets/streak_ladder.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, int streak) => tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StreakLadder(streak: streak, duration: const Duration(milliseconds: 1200)),
      ),
    ));

void main() {
  testWidgets('le gros émoji grimpe jusqu\'au palier de la série', (tester) async {
    await _pump(tester, 13);
    // Au départ : aucun palier atteint, seulement la rangée des paliers.
    expect(find.text('⚡'), findsOneWidget);
    await tester.pumpAndSettle();
    // 13 victoires = palier ⚡ : en gros et dans la rangée.
    expect(find.text('⚡'), findsNWidgets(2));
    expect(find.text('🌋'), findsOneWidget);
    // Paliers suivants en gris.
    expect(find.byType(ColorFiltered), findsNWidgets(2));
  });

  testWidgets('au dernier palier, tout est allumé', (tester) async {
    await _pump(tester, 31);
    await tester.pumpAndSettle();
    expect(find.text('👑'), findsNWidgets(2));
    expect(find.byType(ColorFiltered), findsNothing);
  });

  test('durée du défilement : environ 0,2 s par victoire, entre 1,2 et 3 s', () {
    expect(StreakLadder.durationFor(2), const Duration(milliseconds: 1200));
    expect(StreakLadder.durationFor(13), const Duration(milliseconds: 2600));
    expect(StreakLadder.durationFor(31), const Duration(milliseconds: 3000));
  });
}
