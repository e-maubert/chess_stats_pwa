import 'package:material_ui/material_ui.dart';

/// Rouleau façon machine à sous : les [options] défilent verticalement
/// plusieurs fois en ralentissant, puis s'arrêtent sur [selected]. Les noms
/// voisins sont estompés. Style de texte : celui du [DefaultTextStyle].
/// Avec « réduire les animations », [selected] est affiché d'emblée.
class TimeClassRoulette extends StatefulWidget {
  final List<String> options;
  final int selected;

  const TimeClassRoulette({super.key, required this.options, required this.selected});

  /// Durée du défilement et nombre de tours complets avant l'arrêt.
  static const Duration duration = Duration(milliseconds: 1800);
  static const int turns = 3;

  @override
  State<TimeClassRoulette> createState() => _TimeClassRouletteState();
}

class _TimeClassRouletteState extends State<TimeClassRoulette> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: TimeClassRoulette.duration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final line = (style.fontSize ?? 36) * 1.25;
    final count = widget.options.length;
    // Position finale : plusieurs tours puis l'option choisie.
    final end = (TimeClassRoulette.turns * count + widget.selected).toDouble();
    return SizedBox(
      height: line * 2,
      // Fondu en haut et en bas : les noms voisins s'effacent vers les
      // bords au lieu d'être coupés net (masque : seule l'opacité compte).
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
          stops: [0, 0.3, 0.7, 1],
        ).createShader(bounds),
        child: ClipRect(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final position = end * Curves.easeOutQuart.transform(_controller.value);
              final first = position.floor() - 1;
              return LayoutBuilder(
                builder: (context, constraints) => Stack(
                  children: [
                    for (var i = first; i <= first + 3; i++)
                      Positioned(
                        left: 0,
                        right: 0,
                        top: constraints.maxHeight / 2 + (i - position) * line - line / 2,
                        height: line,
                        child: Opacity(
                          opacity: (1 - (i - position).abs() * 0.75).clamp(0.0, 1.0),
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(widget.options[i % count], maxLines: 1),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
