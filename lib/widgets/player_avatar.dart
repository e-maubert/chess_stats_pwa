import 'package:material_ui/material_ui.dart';
import 'package:chess_stats_pwa/l10n/app_localizations.dart';

/// Photo de profil du joueur, ou l'initiale de son pseudo s'il n'en a pas
/// (ou tant qu'elle n'est pas chargée). Couleur : celle du texte de la
/// diapositive.
class PlayerAvatar extends StatelessWidget {
  final String username;
  final String? url;

  final double size;

  /// Ombre portée (diapositives) ; sans elle, dans une petite carte.
  final bool shadow;

  /// Photo affichée par le navigateur (balise <img>) plutôt que dessinée par
  /// Flutter : sous Firefox, dans le panneau des filtres, la photo dessinée
  /// disparaissait au premier mouvement de souris.
  final bool htmlPhoto;

  const PlayerAvatar({
    super.key,
    required this.username,
    this.url,
    this.size = 96,
    this.shadow = true,
    this.htmlPhoto = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final initial = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: color.withValues(alpha: 0.18),
      child: Text(
        username.isEmpty ? '?' : username.characters.first.toUpperCase(),
        style: TextStyle(color: color, fontSize: size * 0.4, fontWeight: FontWeight.w900),
      ),
    );
    final url = this.url;
    return Semantics(
      label: AppLocalizations.of(context)!.recapAvatar(username),
      image: true,
      child: ExcludeSemantics(
        child: Container(
          // Ombre portée plutôt qu'un contour : la photo se détache du fond.
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow:
                shadow ? const [BoxShadow(color: Color(0x59000000), blurRadius: 18, offset: Offset(0, 6))] : null,
          ),
          child: ClipOval(
            child: url == null
                ? initial
                : Image.network(
                    url,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    // Image d'un autre site : balise <img> si le navigateur
                    // refuse de la lire directement.
                    webHtmlElementStrategy:
                        htmlPhoto ? WebHtmlElementStrategy.prefer : WebHtmlElementStrategy.fallback,
                    errorBuilder: (_, __, ___) => initial,
                    frameBuilder: (_, child, frame, synchronous) => synchronous || frame != null ? child : initial,
                  ),
          ),
        ),
      ),
    );
  }
}
