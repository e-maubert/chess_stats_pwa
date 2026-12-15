import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:chess_stats_pwa/l10n/app_localizations.dart';

/// Une diapositive : une illustration ([illustration]), un petit titre,
/// une grande valeur (chiffre ou nom), sa légende ([caption], ex. l'unité),
/// un élément visuel ([highlight], dont les textes prennent la couleur de
/// la diapositive), quelques lignes de détail, puis un conseil mis en avant
/// ([tip]). [action] (ex. un bouton) s'affiche dessous.
class StorySlide {
  final Widget? illustration;
  final String? label;

  /// null : pas de grande valeur (ex. diapositive faite d'un [highlight]).
  final String? value;
  final String? caption;
  final Widget? highlight;
  final List<String> details;
  final String? tip;
  final Widget? action;

  /// Valeur plus petite que le titre, pour une courte précision sous
  /// celui-ci plutôt qu'un chiffre phare.
  final bool smallValue;

  /// Effet compteur : la valeur défile de 0 à [countTo], affichée par
  /// [countFormat] (qui doit donner [value] pour [countTo]) ; le reste de
  /// la diapositive apparaît une fois le compte atteint. null : valeur
  /// affichée d'emblée.
  final double? countTo;
  final String Function(double value)? countFormat;

  /// Durée et courbe du compte (par défaut [StorySlides.countDuration],
  /// rapide au début puis ralenti).
  final Duration? countDuration;
  final Curve countCurve;

  /// Style ajouté à la valeur selon le nombre affiché pendant le compte
  /// (ex. couleur qui s'échauffe) ; null : style habituel.
  final TextStyle? Function(double value)? countStyle;

  /// Élément animé affiché à la place de [value] (qui reste son texte pour
  /// les lecteurs d'écran et la taille), ex. une roulette ; le reste de la
  /// diapositive apparaît après [revealAfter].
  final Widget? valueWidget;
  final Duration? revealAfter;

  /// Élément affiché juste sous la valeur, en même temps qu'elle (pas
  /// caché pendant le compte), ex. des pastilles qui se remplissent avec
  /// le compteur.
  final Widget? valueExtra;

  const StorySlide({
    this.illustration,
    this.label,
    this.value,
    this.caption,
    this.highlight,
    this.details = const [],
    this.tip,
    this.action,
    this.smallValue = false,
    this.countTo,
    this.countFormat,
    this.countDuration,
    this.countCurve = Curves.easeOutCubic,
    this.countStyle,
    this.valueWidget,
    this.revealAfter,
    this.valueExtra,
  }) : assert((countTo == null) == (countFormat == null) && (countTo == null || value != null));

  bool get counts => countTo != null;
}

/// Diapositives plein écran façon « bilan de l'année » : barre
/// d'avancement en haut, une couleur vive par diapositive. On avance en
/// touchant la droite (ou en faisant glisser, ou avec les flèches du
/// clavier) et on recule en touchant le tiers gauche.
///
/// Composant générique, sans logique métier : réutilisable pour d'autres
/// séries de faits marquants.
class StorySlides extends StatefulWidget {
  final List<StorySlide> slides;

  /// Appelé quand on avance depuis la dernière diapositive.
  final VoidCallback? onFinished;

  /// Appelé à chaque diapositive affichée, avec sa position.
  final ValueChanged<int>? onPageChanged;

  /// Largeur maximale : sur ordinateur, les diapositives gardent un format
  /// de téléphone au centre de l'écran.
  static const double maxWidth = 520;

  /// Durée de l'effet compteur ([StorySlide.countTo]).
  static const Duration countDuration = Duration(milliseconds: 1200);

  const StorySlides({super.key, required this.slides, this.onFinished, this.onPageChanged});

  /// Va à la diapositive [index] des diapositives qui contiennent
  /// [context] (ex. depuis un récapitulatif) ; sans effet hors d'elles.
  static void goTo(BuildContext context, int index) =>
      context.findAncestorStateOfType<_StorySlidesState>()?._goTo(index);

  @override
  State<StorySlides> createState() => _StorySlidesState();
}

class _StorySlidesState extends State<StorySlides> {
  final _controller = PageController();
  int _index = 0;

  static const Duration _transition = Duration(milliseconds: 300);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Diapositive visée : avance d'une diapositive par appui, même pendant
  /// l'animation de la précédente.
  int get _target => _controller.hasClients ? (_controller.page ?? _index.toDouble()).round() : _index;
  int? _pending;

  void _goTo(int index) {
    if (index < 0 || index >= widget.slides.length) return;
    _pending = index;
    _controller.animateToPage(index, duration: _transition, curve: Curves.easeOut).whenComplete(() {
      if (_pending == index) _pending = null;
    });
  }

  void _next() {
    final current = _pending ?? _target;
    if (current < widget.slides.length - 1) {
      _goTo(current + 1);
    } else {
      widget.onFinished?.call();
    }
  }

  void _previous() {
    final current = _pending ?? _target;
    if (current > 0) _goTo(current - 1);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.arrowRight) {
      _next();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
      _previous();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  /// Couleurs de fond / texte de la diapositive [index], prises dans le
  /// thème : lisibles en clair comme en sombre.
  static (Color, Color) _colors(ColorScheme scheme, int index) => switch (index % 4) {
        0 => (scheme.primary, scheme.onPrimary),
        1 => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
        2 => (scheme.tertiary, scheme.onTertiary),
        _ => (scheme.primaryContainer, scheme.onPrimaryContainer),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = _colors(scheme, _index);

    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: StorySlides.maxWidth),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AnimatedContainer(
              duration: _transition,
              color: background,
              child: Stack(
                children: [
                  LayoutBuilder(
                    builder: (context, constraints) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (details) => details.localPosition.dx < constraints.maxWidth / 3 ? _previous() : _next(),
                      child: PageView.builder(
                        controller: _controller,
                        itemCount: widget.slides.length,
                        onPageChanged: (index) {
                          setState(() => _index = index);
                          widget.onPageChanged?.call(index);
                        },
                        itemBuilder: (context, index) => _SlideContent(
                          slide: widget.slides[index],
                          color: _colors(scheme, index).$2,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 16,
                    right: 16,
                    child: _Progress(count: widget.slides.length, index: _index, color: foreground),
                  ),
                  // Flèches pour la souris et les lecteurs d'écran.
                  Positioned(
                    left: 4,
                    bottom: 8,
                    child: IconButton(
                      icon: const Icon(Icons.chevron_left),
                      color: foreground,
                      tooltip: l10n.slidesPrevious,
                      onPressed: _index > 0 ? _previous : null,
                    ),
                  ),
                  Positioned(
                    right: 4,
                    bottom: 8,
                    child: IconButton(
                      icon: const Icon(Icons.chevron_right),
                      color: foreground,
                      tooltip: l10n.slidesNext,
                      onPressed: _index < widget.slides.length - 1 || widget.onFinished != null ? _next : null,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segments d'avancement en haut, un par diapositive.
class _Progress extends StatelessWidget {
  final int count;
  final int index;
  final Color color;

  const _Progress({required this.count, required this.index, required this.color});

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < count; i++)
            Expanded(
              child: Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: i <= index ? 0.9 : 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SlideContent extends StatelessWidget {
  final StorySlide slide;
  final Color color;

  const _SlideContent({required this.slide, required this.color});

  /// Effet compteur : défilement du nombre, puis apparition du reste.
  static const Duration countDuration = StorySlides.countDuration;
  static const Duration revealDuration = Duration(milliseconds: 400);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final valueStyle = slide.value == null
        ? null
        : (slide.smallValue
                ? text.titleMedium
                : slide.value!.length <= 6
                    ? text.displayLarge
                    : text.displaySmall)
            ?.copyWith(color: color, fontWeight: FontWeight.w900);
    // Réglage « réduire les animations » : tout affiché d'emblée.
    final animate = !MediaQuery.of(context).disableAnimations;
    final counts = slide.counts && animate;
    // Délai avant l'apparition du reste : le compte, ou l'élément animé.
    final revealAfter = !animate
        ? null
        : counts
            ? slide.countDuration ?? countDuration
            : slide.revealAfter;

    Widget content(double count, double reveal) {
      final rest = <Widget>[
        if (slide.caption != null)
          Text(
            slide.caption!,
            style: text.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        if (slide.highlight != null) ...[
          const SizedBox(height: 16),
          DefaultTextStyle.merge(
            style: TextStyle(color: color),
            child: IconTheme.merge(data: IconThemeData(color: color), child: slide.highlight!),
          ),
        ],
        for (final detail in slide.details) ...[
          const SizedBox(height: 12),
          Text(
            detail,
            style: text.titleMedium?.copyWith(color: color),
            textAlign: TextAlign.center,
          ),
        ],
        if (slide.tip != null) ...[
          const SizedBox(height: 20),
          _Tip(text: slide.tip!, color: color),
        ],
        if (slide.action != null) ...[
          const SizedBox(height: 32),
          slide.action!,
        ],
      ];
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (slide.illustration != null) ...[
            DefaultTextStyle.merge(
              style: TextStyle(color: color),
              child: IconTheme.merge(data: IconThemeData(color: color), child: slide.illustration!),
            ),
            const SizedBox(height: 20),
          ],
          if (slide.label != null)
            Text(
              slide.label!,
              style: text.titleLarge?.copyWith(color: color, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          if (slide.value != null) ...[
            const SizedBox(height: 16),
            Semantics(
              // Lecteurs d'écran : la valeur finale, pas le défilement.
              label: slide.value,
              child: ExcludeSemantics(
                excluding: counts || slide.valueWidget != null,
                child: slide.valueWidget != null
                    ? DefaultTextStyle.merge(style: valueStyle, textAlign: TextAlign.center, child: slide.valueWidget!)
                    : Text(
                        counts && count < 1 ? slide.countFormat!(slide.countTo! * count) : slide.value!,
                        style: slide.countStyle == null
                            ? valueStyle
                            : valueStyle?.merge(slide.countStyle!(counts ? slide.countTo! * count : slide.countTo ?? 0)),
                        textAlign: TextAlign.center,
                      ),
              ),
            ),
          ],
          // Le reste garde sa place pendant le compte (pas de saut) et
          // apparaît en remontant légèrement.
          if (slide.valueExtra != null) ...[
            const SizedBox(height: 12),
            DefaultTextStyle.merge(
              style: TextStyle(color: color),
              child: IconTheme.merge(data: IconThemeData(color: color), child: slide.valueExtra!),
            ),
            const SizedBox(height: 12),
          ],
          if (rest.isNotEmpty)
            Opacity(
              opacity: reveal,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - reveal)),
                child: Column(mainAxisSize: MainAxisSize.min, children: rest),
              ),
            ),
        ],
      );
    }

    final total = (revealAfter ?? Duration.zero) + revealDuration;
    final countShare = (revealAfter ?? Duration.zero).inMilliseconds / total.inMilliseconds;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 48, 28, 64),
      // Entrée de la valeur en grossissant, à chaque diapositive.
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.85, end: 1),
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
        child: Center(
          child: SingleChildScrollView(
            child: revealAfter != null
                ? TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: total,
                    builder: (context, t, _) => content(
                      (counts ? slide.countCurve : Curves.easeOutCubic).transform((t / countShare).clamp(0.0, 1.0)),
                      Curves.easeOut.transform(((t - countShare) / (1 - countShare)).clamp(0.0, 1.0)),
                    ),
                  )
                : content(1, 1),
          ),
        ),
      ),
    );
  }
}

/// Conseil mis en avant : ampoule et texte dans un encadré translucide.
class _Tip extends StatelessWidget {
  final String text;
  final Color color;

  const _Tip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
