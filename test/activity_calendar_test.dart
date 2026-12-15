import 'package:chess_stats_pwa/widgets/activity_calendar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('une case par jour, alignée sur son jour de la semaine', (tester) async {
    // 30 jours jusqu'au dimanche 29 novembre 2026 : du samedi 31 octobre.
    final daily = List.filled(30, 0)..[29] = 3;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ActivityCalendar(
          dailyGames: daily,
          lastDay: DateTime(2026, 11, 29),
          duration: const Duration(milliseconds: 1200),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    // Semaine commençant le dimanche (anglais) : 6 cases vides avant le samedi.
    expect(find.byType(AnimatedContainer), findsNWidgets(36));
    expect(find.text('S'), findsNWidgets(2));
  });
}
