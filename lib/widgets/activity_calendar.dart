import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

/// Calendrier d'activité : une case par jour (du plus ancien de
/// [dailyGames] à [lastDay]), rangée par jour de la semaine, plus ou moins
/// foncée selon le nombre de parties. Les cases s'allument dans l'ordre
/// pendant [duration] (en même temps que le compteur, avec la même
/// [curve]). Avec « réduire les animations », tout est affiché d'emblée.
class ActivityCalendar extends StatelessWidget {
  final List<int> dailyGames;
  final DateTime lastDay;
  final Duration duration;
  final Curve curve;

  static const double _cell = 24;
  static const double _gap = 5;

  const ActivityCalendar({
    super.key,
    required this.dailyGames,
    required this.lastDay,
    required this.duration,
    this.curve = Curves.easeOutCubic,
  });

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final locale = Localizations.localeOf(context).toString();
    final firstWeekday = MaterialLocalizations.of(context).firstDayOfWeekIndex; // 0 = dimanche
    final firstDay = DateTime(lastDay.year, lastDay.month, lastDay.day - dailyGames.length + 1);
    // Cases vides avant le premier jour pour l'aligner sur sa colonne.
    final leading = (firstDay.weekday % 7 - firstWeekday) % 7;
    final most = dailyGames.fold(0, (a, b) => a > b ? a : b);
    final letter = DateFormat.EEEEE(locale);
    final labelStyle = Theme.of(context).textTheme.labelSmall?.copyWith(color: color.withValues(alpha: 0.7));

    Widget cell(Color? fill) => AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: _cell,
          height: _cell,
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(5)),
        );

    Widget calendar(double progress) {
      final lit = (dailyGames.length * progress).ceil();
      final cells = <Widget>[
        for (var i = 0; i < leading; i++) cell(null),
        for (var i = 0; i < dailyGames.length; i++)
          cell(color.withValues(
            alpha: i >= lit || dailyGames[i] == 0 ? 0.12 : 0.35 + 0.65 * dailyGames[i] / most,
          )),
      ];
      return SizedBox(
        width: 7 * _cell + 6 * _gap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (var i = 0; i < 7; i++)
                  SizedBox(
                    width: _cell,
                    child: Text(
                      // 1er janvier 2023 = dimanche : jour [firstWeekday + i].
                      letter.format(DateTime(2023, 1, 1 + (firstWeekday + i) % 7)),
                      style: labelStyle,
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: _gap),
            Wrap(spacing: _gap, runSpacing: _gap, children: cells),
          ],
        ),
      );
    }

    final animate = !MediaQuery.of(context).disableAnimations;
    return ExcludeSemantics(
      child: animate
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: duration,
              curve: curve,
              builder: (context, progress, _) => calendar(progress),
            )
          : calendar(1),
    );
  }
}
