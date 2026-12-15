import 'package:chess_stats_pwa/l10n/app_localizations.dart';
import 'package:chess_stats_pwa/widgets/story_slides.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pump(WidgetTester tester, StorySlide slide, {bool disableAnimations = false}) async {
  await tester.pumpWidget(MaterialApp(
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: disableAnimations),
      child: Scaffold(body: StorySlides(slides: [slide])),
    ),
  ));
}

double _opacityOf(WidgetTester tester, String text) =>
    tester.widget<Opacity>(find.ancestor(of: find.text(text), matching: find.byType(Opacity)).first).opacity;

const _slide = StorySlide(
  label: 'Parties jouées',
  value: '120',
  countTo: 120,
  countFormat: _whole,
  details: ['Tous les jours ou presque.'],
);

String _whole(double value) => '${value.round()}';

void main() {
  testWidgets('compteur : la valeur défile jusqu\'au nombre, puis le texte apparaît', (tester) async {
    await _pump(tester, _slide);

    await tester.pump(const Duration(milliseconds: 300));
    final shown = int.parse(tester.widget<Text>(find.textContaining(RegExp(r'^\d+$'))).data!);
    expect(shown, inExclusiveRange(0, 120));
    expect(_opacityOf(tester, 'Tous les jours ou presque.'), 0);

    await tester.pumpAndSettle();
    expect(find.text('120'), findsOneWidget);
    expect(_opacityOf(tester, 'Tous les jours ou presque.'), 1);
  });

  testWidgets('animations réduites : valeur et texte affichés d\'emblée', (tester) async {
    await _pump(tester, _slide, disableAnimations: true);
    await tester.pump();
    expect(find.text('120'), findsOneWidget);
    expect(_opacityOf(tester, 'Tous les jours ou presque.'), 1);
  });
}
