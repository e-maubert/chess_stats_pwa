import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Cadran de 24 heures : une barre par heure, en rayon, d'autant plus
/// longue (échelle logarithmique) que le joueur y joue (minuit en haut, midi en bas). Pendant
/// [duration] (en même temps que le compteur, avec la même [curve]), les
/// barres poussent et l'aiguille tourne jusqu'à [favorite], dont la barre
/// ressort. [hourLabel] écrit les repères 0, 6, 12 et 18 h. Avec « réduire
/// les animations », tout est affiché d'emblée.
class HourDial extends StatelessWidget {
  final List<int> games;
  final int favorite;
  final Duration duration;
  final Curve curve;
  final String Function(int hour) hourLabel;

  static const double size = 220;

  const HourDial({
    super.key,
    required this.games,
    required this.favorite,
    required this.duration,
    required this.hourLabel,
    this.curve = Curves.easeOutCubic,
  }) : assert(games.length == 24);

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(color: color.withValues(alpha: 0.75));
    Widget dial(double progress) => CustomPaint(
          size: const Size.square(size),
          painter: _DialPainter(
            games: games,
            hand: favorite * progress,
            progress: progress,
            color: color,
            labels: {for (final hour in const [0, 6, 12, 18]) hour: hourLabel(hour)},
            labelStyle: labelStyle ?? TextStyle(color: color, fontSize: 11),
          ),
        );
    final animate = !MediaQuery.of(context).disableAnimations;
    return ExcludeSemantics(
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: duration,
              curve: curve,
              builder: (context, progress, _) => dial(progress),
            )
          : dial(1),
    );
  }
}

class _DialPainter extends CustomPainter {
  final List<int> games;

  /// Heure pointée par l'aiguille (décimale pendant qu'elle tourne).
  final double hand;
  final double progress;
  final Color color;
  final Map<int, String> labels;
  final TextStyle labelStyle;

  _DialPainter({
    required this.games,
    required this.hand,
    required this.progress,
    required this.color,
    required this.labels,
    required this.labelStyle,
  });

  static const double _inner = 0.26; // rayon intérieur, en part du demi-côté
  static const double _outer = 0.72; // bout des barres les plus longues (les repères sont au-delà)

  /// Angle d'une heure : 0 h en haut, sens des aiguilles d'une montre.
  static double _angle(double hour) => -math.pi / 2 + hour * 2 * math.pi / 24;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final half = size.shortestSide / 2;
    final inner = half * _inner;
    final most = games.fold(0, math.max);
    final pointed = hand.round() % 24;

    // Cercle de fond.
    canvas.drawCircle(center, inner - 4, Paint()..color = color.withValues(alpha: 0.12));

    for (var hour = 0; hour < 24; hour++) {
      final direction = Offset(math.cos(_angle(hour.toDouble())), math.sin(_angle(hour.toDouble())));
      // Échelle logarithmique : les heures peu jouées ressortent, les
      // heures très chargées sont tassées.
      final share = most == 0 ? 0.0 : math.log(1 + games[hour]) / math.log(1 + most);
      final length = games[hour] == 0 ? 0.0 : math.max(3.0, (half * (_outer - _inner)) * share * progress);
      final highlighted = hour == pointed && progress > 0;
      final paint = Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = half * 0.075
        ..color = color.withValues(alpha: highlighted ? 1 : (games[hour] == 0 ? 0.15 : 0.45));
      final start = center + direction * inner;
      // Heure sans partie : petit point, pour garder le tour du cadran.
      canvas.drawLine(start, start + direction * length, paint);
    }

    // Repères 0, 6, 12, 18 h autour du cadran.
    for (final MapEntry(key: hour, value: label) in labels.entries) {
      final painter = TextPainter(text: TextSpan(text: label, style: labelStyle), textDirection: TextDirection.ltr)
        ..layout();
      final direction = Offset(math.cos(_angle(hour.toDouble())), math.sin(_angle(hour.toDouble())));
      final at = center + direction * (half * 0.9);
      painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
    }

    // Aiguille et axe.
    final handDirection = Offset(math.cos(_angle(hand)), math.sin(_angle(hand)));
    canvas.drawLine(
      center,
      center + handDirection * (inner - 10),
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4
        ..color = color,
    );
    canvas.drawCircle(center, 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.hand != hand || old.progress != progress || old.color != color || old.games != games;
}
