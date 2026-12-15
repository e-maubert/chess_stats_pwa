import 'package:material_ui/material_ui.dart';

/// Une tuile de [StatTiles] : icône, chiffre et libellé court. Avec
/// [accent] (ex. [AppTheme.winBadge]), l'icône est blanche sur une pastille
/// de cette couleur.
typedef StatTile = ({IconData icon, String value, String label, Color? accent});

/// Quelques chiffres clés en tuiles côte à côte (icône, chiffre en gros,
/// libellé dessous), sur un fond translucide de la couleur du texte :
/// lisibles sur tous les fonds de diapositive. Passent à la ligne sur un
/// écran étroit.
class StatTiles extends StatelessWidget {
  final List<StatTile> tiles;

  const StatTiles(this.tiles, {super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tile in tiles)
          Container(
            width: 92,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (tile.accent case final accent?)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
                    child: Icon(tile.icon, color: Colors.white, size: 18),
                  )
                else
                  Icon(tile.icon, color: color, size: 22),
                const SizedBox(height: 6),
                Text(
                  tile.value,
                  style: text.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                Text(
                  tile.label,
                  style: text.bodySmall?.copyWith(color: color),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
