import 'package:material_ui/material_ui.dart';

/// Barre horizontale en trois couleurs : victoires (vert), nulles (gris),
/// défaites (rouge), proportionnelles au nombre de parties.
class ResultBar extends StatelessWidget {
  final int wins;
  final int draws;
  final int losses;
  final double width;
  final double height;

  /// Coins ; arrondis par défaut.
  final BorderRadius? borderRadius;

  /// Atténuation des couleurs (joueur comparé).
  final double opacity;

  const ResultBar({
    super.key,
    required this.wins,
    required this.draws,
    required this.losses,
    this.width = 160,
    this.height = 12,
    this.borderRadius,
    this.opacity = 1,
  });

  @override
  Widget build(BuildContext context) {
    Widget segment(int flex, Color color) =>
        flex > 0 ? Expanded(flex: flex, child: Container(color: color.withValues(alpha: opacity))) : const SizedBox.shrink();

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(height / 2),
        child: Row(
          children: [
            segment(wins, Colors.green),
            segment(draws, Colors.grey),
            segment(losses, Colors.red),
          ],
        ),
      ),
    );
  }
}
