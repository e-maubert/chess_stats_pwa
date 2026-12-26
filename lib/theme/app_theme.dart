import 'package:material_ui/material_ui.dart';

import '../models/move_quality.dart';
import '../services/draw_outcome_service.dart';
import '../services/draw_stats_service.dart';

/// Thèmes clair et sombre de l'app, à partir de la même couleur de base.
class AppTheme {
  static const Color _seed = Colors.blue;

  /// Titre de la barre du haut centré sur toutes les pages et toutes les
  /// plateformes (par défaut, Flutter ne le centre que sur iOS / macOS).
  static const AppBarTheme _appBarTheme = AppBarTheme(centerTitle: true);

  static final ThemeData light = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed),
    appBarTheme: _appBarTheme,
    useMaterial3: true,
  );

  /// Fond du mode sombre : gris très foncé neutre plutôt que le noir bleuté
  /// généré à partir de la couleur de base (ni noir pur, trop contrasté
  /// avec le texte blanc).
  static const Color darkBackground = Color(0xFF191919);

  // Surfaces, textes et bordures du mode sombre en gris neutres (sans
  // teinte bleue) ; le bleu reste réservé aux accents (puces, courbe...).
  static final ThemeData dark = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: Brightness.dark).copyWith(
      surface: darkBackground,
      surfaceDim: darkBackground,
      surfaceBright: const Color(0xFF3A3A3A),
      surfaceContainerLowest: const Color(0xFF141414),
      surfaceContainerLow: const Color(0xFF1E1E1E),
      surfaceContainer: const Color(0xFF232323),
      surfaceContainerHigh: const Color(0xFF2B2B2B),
      surfaceContainerHighest: const Color(0xFF353535),
      onSurface: const Color(0xFFE6E6E6),
      onSurfaceVariant: const Color(0xFFC6C6C6),
      outline: const Color(0xFF8F8F8F),
      outlineVariant: const Color(0xFF444444),
    ),
    appBarTheme: _appBarTheme,
    useMaterial3: true,
  );

  static bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  // Textes colorés (variation de classement, écart de temps) : teintes
  // foncées sur fond clair, claires sur fond sombre, pour rester lisibles.
  static Color positiveText(BuildContext context) =>
      _isDark(context) ? Colors.green.shade300 : Colors.green.shade700;

  static Color negativeText(BuildContext context) =>
      _isDark(context) ? Colors.red.shade300 : Colors.red.shade700;

  /// Trait des adversaires sur un graphique, un peu estompé pour laisser
  /// ressortir celui du joueur.
  static Color opponentLine(ColorScheme scheme) => scheme.onSurfaceVariant.withValues(alpha: 0.8);

  /// Courbe « Joueurs de ton niveau » du diagramme « Ton profil » : orangée,
  /// distincte du joueur (couleur principale) et de ses adversaires (gris).
  static Color levelLine(BuildContext context) =>
      _isDark(context) ? Colors.orange.shade300 : Colors.orange.shade800;

  /// Joueur choisi dans « Comparer à » : violet, distinct du joueur affiché
  /// (bleu), de ses adversaires (gris) et des joueurs de son niveau (orangé).
  static Color comparedPlayerLine(BuildContext context) =>
      _isDark(context) ? Colors.purple.shade200 : Colors.purple.shade600;

  /// Couleur de la courbe de classement d'une cadence, lisible sur les deux
  /// thèmes.
  static Color timeClassColor(BuildContext context, String timeClass) {
    final dark = _isDark(context);
    return switch (timeClass) {
      'bullet' => dark ? Colors.orange.shade300 : Colors.orange.shade800,
      'blitz' => dark ? Colors.lightBlue.shade300 : Colors.blue.shade700,
      _ => dark ? Colors.purple.shade200 : Colors.purple.shade500,
    };
  }

  /// Pastilles victoires / nulles / défaites : fond plein et texte blanc,
  /// lisibles sur n'importe quel fond (diapositives colorées du bilan).
  static final Color winBadge = Colors.green.shade700;
  static final Color drawBadge = Colors.blueGrey.shade600;
  static final Color lossBadge = Colors.red.shade700;

  /// Nombre de victoires d'affilée selon le palier atteint (StreakTiers,
  /// ✌️ 🎯 🔥 🚀 ⚡ 🌋 👑) : couleur habituelle du texte pour les deux
  /// premiers, puis orange de plus en plus vif, et or pour le dernier.
  /// Ombre sombre pour rester lisible sur tous les fonds des diapositives,
  /// halo orangé autour de l'or.
  static TextStyle? streakTierStyle(int tier) {
    const colors = [Color(0xFFFF9800), Color(0xFFFF6D00), Color(0xFFFF3D00), Color(0xFFDD2C00)];
    const shade = Shadow(color: Color(0xA6000000), blurRadius: 3, offset: Offset(0, 1.5));
    if (tier < 2) return null;
    if (tier >= 2 + colors.length) {
      return const TextStyle(
        color: Color(0xFFFFB300),
        shadows: [shade, Shadow(color: Color(0x99FF6F00), blurRadius: 22)],
      );
    }
    return TextStyle(color: colors[tier - 2], shadows: const [shade]);
  }

  /// Couleur de chaque niveau de forme (FormLevel, du pire au meilleur) :
  /// rouge, orange, gris-bleu, vert, puis or « légendaire ». Pièce dessinée
  /// sur un disque clair : lisible dans les deux thèmes.
  static final List<Color> _formColors = [
    Colors.red.shade600,
    Colors.orange.shade600,
    Colors.blueGrey.shade300,
    Colors.green.shade500,
    const Color(0xFFE0B23A),
  ];

  static Color formColor(int levelIndex) => _formColors[levelIndex];

  static Color warningText(BuildContext context) =>
      _isDark(context) ? Colors.amber.shade300 : Colors.amber.shade800;

  /// Bleu du logo (case bleue de l'échiquier, design/logo.svg).
  static const Color logoBlue = Color(0xFF3F6DB3);

  // Carte des pays : teintes du bleu du logo, de la plus claire (pays peu
  // joué) à la plus foncée et intense (pays le plus joué). Mêmes teintes
  // dans les deux thèmes : un bleu intense signifie toujours beaucoup de
  // parties, et la légende ne change pas.
  static const Color _mapLow = Color(0xFFB4C8EA);
  static const Color _mapHigh = Color(0xFF1C3A70);

  /// Couleur d'un pays joué, [intensity] entre 0 et 1. La teinte médiane
  /// est celle du logo.
  static Color mapCountryColor(double intensity) => intensity <= 0.5
      ? Color.lerp(_mapLow, logoBlue, intensity * 2)!
      : Color.lerp(logoBlue, _mapHigh, (intensity - 0.5) * 2)!;

  /// Pays contre lesquels aucune partie n'a été jouée : gris neutre. En
  /// sombre, assez clair pour que les bleus les plus foncés s'en détachent.
  static Color mapEmptyCountry(BuildContext context) =>
      _isDark(context) ? const Color(0xFF5A5A5A) : const Color(0xFFDCDCDC);

  /// Mer (fond de la carte). En sombre, un peu plus clair que la page pour
  /// que les pays bleu foncé restent lisibles.
  static Color mapBackground(BuildContext context) => _isDark(context)
      ? const Color(0xFF333333)
      : Theme.of(context).colorScheme.surfaceContainerLow;

  /// Contour du pays sélectionné : en clair, gris moyen à 40 % du blanc
  /// vers le noir (#999999), le noir et le gris foncé étant trop durs ; en
  /// sombre, couleur du texte.
  static Color mapSelectedBorder(BuildContext context) => _isDark(context)
      ? Theme.of(context).colorScheme.onSurface
      : const Color(0xFF999999);

  // Carte « Performance » : rouge foncé (0 %) → jaune (50 %, équilibre) →
  // vert foncé (100 %), d'après la palette RdYlGn de ColorBrewer. La clarté
  // varie avec la teinte : plus on s'éloigne de 50 %, plus c'est foncé, ce
  // qui reste lisible quand le rouge et le vert se confondent (daltonisme).
  // Mêmes teintes dans les deux thèmes, comme le bleu de l'autre carte.
  static const List<Color> _performanceStops = [
    Color(0xFFA50026), // 0 %
    Color(0xFFF46D43), // 25 %
    Color(0xFFFEE08B), // 50 %
    Color(0xFF66BD63), // 75 %
    Color(0xFF006837), // 100 %
  ];

  /// Couleur d'un pays selon sa performance [score], entre 0 et 1.
  static Color performanceColor(double score) {
    final position = score.clamp(0.0, 1.0) * (_performanceStops.length - 1);
    final index = position.floor().clamp(0, _performanceStops.length - 2);
    return Color.lerp(_performanceStops[index], _performanceStops[index + 1], position - index)!;
  }

  /// Couleur d'une classe de performance du cadran des heures de jeu,
  /// [index] de 0 (la plus faible) à 4 (la meilleure) : mêmes teintes que la
  /// carte Performance, jaune pour l'équilibre.
  static Color performanceBandColor(int index) => _performanceStops[index];

  /// Pays joués mais trop peu pour juger la performance : gris distinct de
  /// celui des pays jamais rencontrés (plus foncé en clair, plus clair en
  /// sombre).
  static Color mapNotEnoughGames(BuildContext context) =>
      _isDark(context) ? const Color(0xFF8C8C8C) : const Color(0xFFAFAFAF);

  /// Marqueurs des points forts (flèche vers le haut) et des points faibles
  /// (flèche vers le bas) : teintes soutenues pour que l'icône et le
  /// chiffre blancs restent lisibles.
  static const Color strengthMarker = Color(0xFF1B7A3A);
  static const Color weaknessMarker = Color(0xFFB3261E);

  /// Marqueurs des 3 pays les plus rencontrés : or, argent, bronze. Teintes
  /// soutenues pour que l'icône et le chiffre blancs restent lisibles.
  static const List<Color> podiumColors = [
    Color(0xFFA67C00), // or
    Color(0xFF6B7682), // argent
    Color(0xFF8C5A2B), // bronze
  ];

  // Carte « Qualité des coups » : une couleur par qualité (parts de
  // l'anneau et pastilles de la légende), mêmes teintes dans les deux
  // thèmes. Du turquoise (coups brillants) au rouge (gaffes), en passant
  // par les verts (bons coups) puis jaune / orange (imprécisions, erreurs).
  static const Map<MoveQuality, Color> _moveQualityColors = {
    MoveQuality.theory: Color(0xFFA88865),
    MoveQuality.genius: Color(0xFF1BB5A6),
    MoveQuality.great: Color(0xFF4F86D9),
    MoveQuality.onlyMove: Color(0xFF9B6BD6),
    MoveQuality.perfect: Color(0xFF2E9E4F),
    MoveQuality.veryGood: Color(0xFF7CC26B),
    MoveQuality.decent: Color(0xFFB9C96A),
    MoveQuality.imprecise: Color(0xFFF2C94C),
    MoveQuality.mistake: Color(0xFFF2994A),
    MoveQuality.miss: Color(0xFFE07A8A),
    MoveQuality.blunder: Color(0xFFD32F2F),
  };

  static Color moveQualityColor(MoveQuality quality) => _moveQualityColors[quality]!;

  /// Opacité de l'anneau fin des adversaires (carte « Qualité des coups ») :
  /// mêmes couleurs que l'anneau du joueur, en retrait.
  static const double opponentRingOpacity = 0.55;

  /// Couleurs de la vue simple : bons coups en vert, imprécisions et
  /// erreurs en rouge clair, gaffes en rouge vif (lisibles sur les deux
  /// thèmes).
  static const Map<MoveQualityGroup, Color> _moveQualityGroupColors = {
    MoveQualityGroup.good: Color(0xFF43A35A),
    MoveQualityGroup.bad: Color(0xFFF19A9A),
    MoveQualityGroup.blunder: Color(0xFFD32F2F),
  };

  static Color moveQualityGroupColor(MoveQualityGroup group) => _moveQualityGroupColors[group]!;

  /// Carte « Parties nulles » : une couleur par raison (barre et pastilles),
  /// mêmes teintes dans les deux thèmes. Ni vert ni rouge, gardés pour le
  /// bilan ([drawOutcomeColor]) : une raison n'est ni bonne ni mauvaise.
  static const Map<DrawCause, Color> _drawCauseColors = {
    DrawCause.repetition: Color(0xFF4F86D9),
    DrawCause.agreement: Color(0xFF5BB8D6),
    DrawCause.stalemate: Color(0xFF9B6BD6),
    DrawCause.playerOutOfTime: Color(0xFFE59A5C),
    DrawCause.opponentOutOfTime: Color(0xFFD07FBF),
    DrawCause.insufficientMaterial: Color(0xFFA88865),
    DrawCause.fiftyMoves: Color(0xFFD9B84A),
    DrawCause.other: Color(0xFF8C8C8C),
  };

  static Color drawCauseColor(DrawCause cause) => _drawCauseColors[cause]!;

  /// Bilan des nulles : vert pour une défaite évitée, gris équilibrée, rouge
  /// pour une victoire manquée (lisibles sur les deux thèmes).
  static const Map<DrawOutcome, Color> _drawOutcomeColors = {
    DrawOutcome.defeatAvoided: Color(0xFF43A35A),
    DrawOutcome.balanced: Color(0xFF8C9AA5),
    DrawOutcome.winMissed: Color(0xFFD32F2F),
  };

  static Color drawOutcomeColor(DrawOutcome outcome) => _drawOutcomeColors[outcome]!;

  /// Flèches sur l'échiquier (fixes : l'échiquier a les mêmes couleurs dans
  /// les deux thèmes) : coup du joueur à corriger, réponse de l'adversaire,
  /// meilleur coup.
  static const Color boardMistakeArrow = Color(0xCCD32F2F);
  static const Color boardReplyArrow = Color(0xCCF2994A);
  static const Color boardBestArrow = Color(0xCC2E7D32);
}
