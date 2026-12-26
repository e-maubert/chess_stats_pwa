import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:chess_stats_pwa/widgets/player_avatar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget app(String? url, {bool htmlPhoto = false}) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: PlayerAvatar(username: 'magnus', url: url, htmlPhoto: htmlPhoto)),
      );

  WebHtmlElementStrategy strategy(WidgetTester tester) =>
      (tester.widget<Image>(find.byType(Image)).image as NetworkImage).webHtmlElementStrategy;

  testWidgets('Sans photo : l\'initiale, sans rien charger', (tester) async {
    await tester.pumpWidget(app(null));
    expect(find.text('M'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('Photo dessinée par Flutter, ou par le navigateur sur demande', (tester) async {
    await tester.pumpWidget(app('https://example.test/photo.jpg'));
    expect(strategy(tester), WebHtmlElementStrategy.fallback);
    await tester.pumpWidget(app('https://example.test/photo.jpg', htmlPhoto: true));
    expect(strategy(tester), WebHtmlElementStrategy.prefer);
    // En attendant la photo : l'initiale.
    expect(find.text('M'), findsOneWidget);
  });
}
