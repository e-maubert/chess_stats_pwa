import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:material_ui/material_ui.dart';

/// Courbe d'un classement (un point par journée), tracée de gauche à droite
/// après [delay] : premier et dernier classement aux deux bouts, plus haut
/// et plus bas atteints marqués d'un anneau. Couleur : celle du texte autour
/// ([DefaultTextStyle]), lisible sur n'importe quel fond de diapositive.
/// Avec « réduire les animations », tracée d'emblée.
class RatingCurve extends StatefulWidget {
  final List<int> ratings;
  final Duration delay;
  final String? semanticLabel;

  const RatingCurve({super.key, required this.ratings, this.delay = Duration.zero, this.semanticLabel});

  static const Duration drawDuration = Duration(milliseconds: 1100);

  @override
  State<RatingCurve> createState() => _RatingCurveState();
}

class _RatingCurveState extends State<RatingCurve> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: RatingCurve.drawDuration);
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else {
      _timer = Timer(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final color = style.color ?? Theme.of(context).colorScheme.onSurface;
    final labelStyle = Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w700);
    return Semantics(
      label: widget.semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 2.2,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    painter: _CurvePainter(
                      widget.ratings,
                      Curves.easeInOut.transform(_controller.value),
                      color,
                      labelStyle ?? TextStyle(color: color),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${widget.ratings.first}', style: labelStyle),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) => Opacity(opacity: _controller.value, child: child),
                    child: Text('${widget.ratings.last}', style: labelStyle),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurvePainter extends CustomPainter {
  final List<int> ratings;
  final double progress;
  final Color color;
  final TextStyle labelStyle;

  _CurvePainter(this.ratings, this.progress, this.color, this.labelStyle);

  @override
  void paint(Canvas canvas, Size size) {
    if (ratings.length < 2) return;
    final low = ratings.reduce(math.min);
    final high = ratings.reduce(math.max);
    final span = math.max(high - low, 1);
    // Marges : place pour les points et les étiquettes du plus haut (au
    // dessus) et du plus bas (en dessous).
    const top = 26.0;
    const bottom = 26.0;
    const side = 6.0;
    Offset at(int i) => Offset(
          side + (size.width - 2 * side) * i / (ratings.length - 1),
          top + (size.height - top - bottom) * (1 - (ratings[i] - low) / span),
        );

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < ratings.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
    final drawn = Path();
    var remaining = total * progress;
    for (final PathMetric metric in metrics) {
      final length = math.min(remaining, metric.length);
      if (length <= 0) break;
      drawn.addPath(metric.extractPath(0, length), Offset.zero);
      remaining -= length;
    }

    // Aire sous la partie tracée, puis la ligne.
    final tip = progress <= 0 ? at(0) : (metrics.isEmpty ? at(0) : _tip(metrics, total * progress));
    final area = Path.from(drawn)
      ..lineTo(tip.dx, size.height)
      ..lineTo(at(0).dx, size.height)
      ..close();
    canvas.drawPath(area, Paint()..color = color.withValues(alpha: 0.15));
    canvas.drawPath(
      drawn,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );

    final dot = Paint()..color = color;
    canvas.drawCircle(at(0), 4, dot);
    if (progress >= 1) canvas.drawCircle(at(ratings.length - 1), 5, dot);

    // Plus haut et plus bas atteints, une fois la courbe arrivée à eux ;
    // pas s'ils tombent sur le début ou la fin, déjà écrits sous la courbe.
    void mark(int value, {required bool above}) {
      if (value == ratings.first || value == ratings.last) return;
      final point = at(ratings.indexOf(value));
      if (progress < 1 && point.dx > tip.dx) return;
      // Anneau, pour les distinguer des points de début et de fin.
      canvas.drawCircle(
        point,
        7,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      final painter = TextPainter(
        text: TextSpan(text: '$value', style: labelStyle.copyWith(fontSize: (labelStyle.fontSize ?? 16) * 0.85)),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (point.dx - painter.width / 2).clamp(0.0, size.width - painter.width);
      painter.paint(canvas, Offset(x, above ? point.dy - painter.height - 6 : point.dy + 8));
    }

    mark(high, above: true);
    mark(low, above: false);
  }

  static Offset _tip(List<PathMetric> metrics, double distance) {
    var remaining = distance;
    for (final metric in metrics) {
      if (remaining <= metric.length) return metric.getTangentForOffset(remaining)!.position;
      remaining -= metric.length;
    }
    final last = metrics.last;
    return last.getTangentForOffset(last.length)!.position;
  }

  @override
  bool shouldRepaint(_CurvePainter old) =>
      old.progress != progress || old.color != color || !identical(old.ratings, ratings);
}
