import 'package:material_ui/material_ui.dart';

import '../services/recap_service.dart';

/// Échelle d'émojis de la série de victoires : pendant [duration] (en même
/// temps que le compteur), le gros émoji grimpe de palier en palier
/// jusqu'à celui de [streak], et la rangée des paliers s'allume au fur et
/// à mesure (les paliers pas encore atteints restent en gris). Avec
/// « réduire les animations », tout est affiché d'emblée.
class StreakLadder extends StatelessWidget {
  final int streak;
  final Duration duration;
  final Curve curve;

  /// Durée du défilement : de quoi voir passer chaque palier (environ
  /// 0,2 s par victoire, entre 1,2 et 3 s).
  static Duration durationFor(int streak) =>
      Duration(milliseconds: (streak * 200).clamp(1200, 3000));

  /// Un émoji par palier de [StreakTiers.thresholds].
  static const List<String> emojis = ['✌️', '🎯', '🔥', '🚀', '⚡', '🌋', '👑'];

  const StreakLadder({super.key, required this.streak, required this.duration, this.curve = Curves.linear})
      : assert(emojis.length == StreakTiers.thresholds.length);

  static const ColorFilter _greyscale = ColorFilter.matrix([
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0.2126, 0.7152, 0.0722, 0, 0, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final animate = !MediaQuery.of(context).disableAnimations;
    Widget ladder(double progress) {
      final tier = StreakTiers.of((streak * progress).round());
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 72,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
                child: FadeTransition(opacity: animation, child: child),
              ),
              child: tier < 0
                  ? const SizedBox.shrink()
                  : Text(emojis[tier], key: ValueKey(tier), style: const TextStyle(fontSize: 56)),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              for (var i = 0; i < emojis.length; i++)
                AnimatedScale(
                  scale: i == tier ? 1.35 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: AnimatedOpacity(
                    opacity: i <= tier ? 1 : 0.35,
                    duration: const Duration(milliseconds: 200),
                    child: i <= tier
                        ? Text(emojis[i], style: const TextStyle(fontSize: 22))
                        : ColorFiltered(
                            colorFilter: _greyscale,
                            child: Text(emojis[i], style: const TextStyle(fontSize: 22)),
                          ),
                  ),
                ),
            ],
          ),
        ],
      );
    }

    return ExcludeSemantics(
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: duration,
              curve: curve,
              builder: (context, progress, _) => ladder(progress),
            )
          : ladder(1),
    );
  }
}
