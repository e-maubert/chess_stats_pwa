import 'package:material_ui/material_ui.dart';

/// Pages qui se suivent dans une diapositive, changées par des flèches et
/// des points cliquables (pas au glisser : le glisser et les appuis
/// changent déjà de diapositive). Un appui dans le carrousel ne fait pas
/// avancer la diapositive. Couleurs : celle du texte de la diapositive.
class PageCarousel extends StatefulWidget {
  final List<Widget> pages;

  /// Infobulles des flèches et libellé d'une page pour les lecteurs d'écran
  /// (« Ouverture 1 sur 3 »).
  final String previousTooltip;
  final String nextTooltip;
  final String Function(int index, int count) pageLabel;

  const PageCarousel({
    super.key,
    required this.pages,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.pageLabel,
  });

  @override
  State<PageCarousel> createState() => _PageCarouselState();
}

class _PageCarouselState extends State<PageCarousel> {
  int _index = 0;

  /// Sens du dernier changement (1 : page suivante), pour l'entrée de la
  /// nouvelle page par la droite ou par la gauche.
  int _direction = 1;

  void _show(int index) {
    if (index == _index || index < 0 || index >= widget.pages.length) return;
    setState(() {
      _direction = index > _index ? 1 : -1;
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final count = widget.pages.length;
    final color = DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    final page = Semantics(label: widget.pageLabel(_index + 1, count), child: widget.pages[_index]);
    if (count < 2) return page;
    return GestureDetector(
      // Garde les appuis pour lui : pas de changement de diapositive.
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                // La page qui arrive entre du côté du sens de navigation, celle
                // qui part sort de l'autre.
                final entering = child.key == ValueKey(_index);
                final from = Offset(0.25 * _direction * (entering ? 1 : -1), 0);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(begin: from, end: Offset.zero).animate(animation),
                    child: child,
                  ),
                );
              },
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [...previous, if (current != null) current],
              ),
              child: KeyedSubtree(key: ValueKey(_index), child: page),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: widget.previousTooltip,
                color: color,
                disabledColor: color.withValues(alpha: 0.3),
                onPressed: _index > 0 ? () => _show(_index - 1) : null,
                icon: const Icon(Icons.chevron_left),
              ),
              for (var i = 0; i < count; i++)
                Semantics(
                  button: true,
                  selected: i == _index,
                  label: widget.pageLabel(i + 1, count),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _show(i),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _index ? 18 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: i == _index ? 1 : 0.35),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ),
              IconButton(
                tooltip: widget.nextTooltip,
                color: color,
                disabledColor: color.withValues(alpha: 0.3),
                onPressed: _index < count - 1 ? () => _show(_index + 1) : null,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
