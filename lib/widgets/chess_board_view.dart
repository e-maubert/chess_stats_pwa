import 'package:material_ui/material_ui.dart';

/// Flèche dessinée sur l'échiquier, d'une case à une autre (ex. `e2`, `e4`).
class BoardArrow {
  final String from;
  final String to;
  final Color color;

  const BoardArrow(this.from, this.to, this.color);
}

/// Pièce qui glisse d'une case à une autre (ex. `e2` → `e4`).
typedef BoardSlide = ({String from, String to});

/// Échiquier : position [fen], vue du côté des blancs ou des noirs
/// ([flipped]), avec des flèches. Pièces dessinées avec les symboles Unicode
/// des échecs (en attendant un jeu de pièces dessiné pour l'app).
///
/// Pour animer un coup : [fen] = position avant le coup, [slides] = pièces
/// qui bougent, [progress] de 0 (case de départ) à 1 (case d'arrivée) ; une
/// pièce prise reste sur sa case jusqu'à l'arrivée.
class ChessBoardView extends StatelessWidget {
  final String fen;
  final bool flipped;
  final List<BoardArrow> arrows;
  final List<BoardSlide> slides;
  final double progress;

  /// Cases du dernier coup joué, surlignées.
  final BoardSlide? highlight;

  /// Description pour les lecteurs d'écran.
  final String? semanticLabel;

  const ChessBoardView({
    super.key,
    required this.fen,
    this.flipped = false,
    this.arrows = const [],
    this.slides = const [],
    this.progress = 1,
    this.highlight,
    this.semanticLabel,
  });

  /// Couleurs des cases, celles de l'échiquier du logo (fixes :
  /// l'échiquier est lisible dans les deux thèmes).
  static const Color lightSquare = Color(0xFFEDE6D6);
  static const Color darkSquare = Color(0xFF3F6DB3);

  /// Surlignage (translucide) des cases du dernier coup.
  static const Color lastMove = Color(0xA6F2C94C);

  /// Pièces blanches (bordées de [blackPiece]) et pièces noires.
  static const Color whitePiece = Color(0xFFFAFAFA);
  static const Color blackPiece = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: CustomPaint(painter: _BoardPainter(fen, flipped, arrows, slides, progress, highlight)),
          ),
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  final String fen;
  final bool flipped;
  final List<BoardArrow> arrows;
  final List<BoardSlide> slides;
  final double progress;
  final BoardSlide? highlight;

  _BoardPainter(this.fen, this.flipped, this.arrows, this.slides, this.progress, this.highlight);

  /// Décalage vertical des pièces vers le bas, en fraction de case. Pions
  /// et tours, petits et à base plate, paraissaient remonter dans leur
  /// case : 0,04 case plus bas (1 pixel sur l'échiquier de 200 px).
  static const double _glyphDrop = 0.11;
  static const Map<String, double> _glyphDrops = {'p': 0.15, 'r': 0.15};

  /// Police de secours de Flutter web qui contient les pièces (♚…♟),
  /// découpée en morceaux par le moteur (« Noto Sans Symbols 2 0 » à « 5 »).
  static const List<String> _symbolsFonts = [
    'Noto Sans Symbols 2 0',
    'Noto Sans Symbols 2 1',
    'Noto Sans Symbols 2 2',
    'Noto Sans Symbols 2 3',
    'Noto Sans Symbols 2 4',
    'Noto Sans Symbols 2 5',
  ];

  /// Symboles pleins (♚…♟) pour les deux camps, suivis du sélecteur
  /// « texte » pour éviter un rendu en émoji.
  static const Map<String, String> _glyphs = {
    'k': '♚',
    'q': '♛',
    'r': '♜',
    'b': '♝',
    'n': '♞',
    'p': '♟',
  };

  /// Colonne (0 = a) et rangée (0 = 1) → coin haut gauche de la case.
  Offset _origin(int file, int rank, double square) =>
      flipped ? Offset((7 - file) * square, rank * square) : Offset(file * square, (7 - rank) * square);

  /// Coin haut gauche de la case [name] (ex. `e4`).
  Offset _squareOrigin(String name, double square) =>
      _origin(name.codeUnitAt(0) - 'a'.codeUnitAt(0), int.parse(name[1]) - 1, square);

  Offset _center(String name, double square) => _squareOrigin(name, square) + Offset(square / 2, square / 2);

  /// Pièces de [fen] par case (ex. `e1` → `K`).
  static Map<String, String> _pieces(String fen) {
    final pieces = <String, String>{};
    final rows = fen.split(' ').first.split('/');
    for (var row = 0; row < rows.length && row < 8; row++) {
      var file = 0;
      for (final char in rows[row].split('')) {
        final empty = int.tryParse(char);
        if (empty != null) {
          file += empty;
          continue;
        }
        pieces['${String.fromCharCode('a'.codeUnitAt(0) + file)}${8 - row}'] = char;
        file++;
      }
    }
    return pieces;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final square = size.width / 8;
    for (var file = 0; file < 8; file++) {
      for (var rank = 0; rank < 8; rank++) {
        final light = (file + rank).isOdd;
        canvas.drawRect(
          _origin(file, rank, square) & Size(square, square),
          Paint()..color = light ? ChessBoardView.lightSquare : ChessBoardView.darkSquare,
        );
      }
    }
    final highlight = this.highlight;
    if (highlight != null) {
      for (final name in [highlight.from, highlight.to]) {
        canvas.drawRect(_squareOrigin(name, square) & Size(square, square), Paint()..color = ChessBoardView.lastMove);
      }
    }
    _paintCoordinates(canvas, square);
    _paintPieces(canvas, square);
    for (final arrow in arrows) {
      _paintArrow(canvas, square, arrow);
    }
  }

  void _paintCoordinates(Canvas canvas, double square) {
    for (var i = 0; i < 8; i++) {
      // Lettres sur la rangée du bas, chiffres sur la colonne de gauche, de
      // la couleur des cases claires sur une case foncée et inversement.
      final file = flipped ? 7 - i : i;
      final rank = flipped ? 7 - i : i;
      _text(canvas, String.fromCharCode('a'.codeUnitAt(0) + file), square * 0.18,
          i.isEven ? ChessBoardView.lightSquare : ChessBoardView.darkSquare,
          topLeft: Offset(i * square + square * 0.78, square * 8 - square * 0.26));
      _text(canvas, '${rank + 1}', square * 0.18, i.isEven ? ChessBoardView.lightSquare : ChessBoardView.darkSquare,
          topLeft: Offset(square * 0.05, (7 - i) * square + square * 0.03));
    }
  }

  void _paintPieces(Canvas canvas, double square) {
    final pieces = _pieces(fen);
    // Pièces en mouvement : jamais sur leur case de départ, même à la fin du
    // glissement (sinon elles y réapparaissent une image, avant la position
    // suivante). Arrivées, elles cachent la pièce prise.
    final sliding = slides;
    final arrived = progress >= 1;
    final hidden = {
      for (final slide in sliding) ...[slide.from, if (arrived) slide.to],
    };
    for (final MapEntry(key: name, value: piece) in pieces.entries) {
      if (!hidden.contains(name)) _paintPiece(canvas, piece, _squareOrigin(name, square), square);
    }
    // Pièces en mouvement par-dessus les autres (et la pièce prise).
    final t = Curves.easeInOut.transform(progress.clamp(0.0, 1.0));
    for (final slide in sliding) {
      final piece = pieces[slide.from];
      if (piece == null) continue;
      final origin = Offset.lerp(_squareOrigin(slide.from, square), _squareOrigin(slide.to, square), t)!;
      _paintPiece(canvas, piece, origin, square);
    }
  }

  /// Pièce [char] (notation FEN) dans la case de coin haut gauche [origin].
  void _paintPiece(Canvas canvas, String char, Offset origin, double square) {
    final glyph = '${_glyphs[char.toLowerCase()] ?? ''}︎';
    final white = char.toUpperCase() == char;
    // Les symboles sont dessinés plus haut que le centre de leur ligne de
    // texte : on les descend pour les centrer dans la case (mesuré avec la
    // police de secours de Flutter web, Noto Sans Symbols 2).
    final drop = _glyphDrops[char.toLowerCase()] ?? _glyphDrop;
    final center = origin + Offset(square / 2, square * (0.5 + drop));
    // Police de symboles d'abord : Flutter web place la police d'émojis en
    // tête des polices de secours dès qu'elle est chargée (drapeaux, émojis
    // du bilan), et le pion ♟, seule pièce qui existe aussi en émoji,
    // s'afficherait alors en émoji gris pour les deux camps.
    final style = TextStyle(fontFamilyFallback: _symbolsFonts, fontSize: square * 0.78, height: 1);
    // Contour, puis remplissage : pièces blanches claires bordées de noir,
    // pièces noires pleines.
    _centered(
      canvas,
      glyph,
      style.copyWith(
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = square * 0.05
          ..strokeJoin = StrokeJoin.round
          ..color = ChessBoardView.blackPiece,
      ),
      center,
    );
    _centered(canvas, glyph, style.copyWith(color: white ? ChessBoardView.whitePiece : ChessBoardView.blackPiece), center);
  }

  void _paintArrow(Canvas canvas, double square, BoardArrow arrow) {
    final start = _center(arrow.from, square);
    final end = _center(arrow.to, square);
    final direction = end - start;
    final length = direction.distance;
    if (length == 0) return;
    final unit = direction / length;
    final head = square * 0.42;
    final width = square * 0.16;
    final shaftEnd = end - unit * head;
    final paint = Paint()
      ..color = arrow.color
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(start + unit * square * 0.15, shaftEnd, paint);
    final normal = Offset(-unit.dy, unit.dx);
    final path = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(shaftEnd.dx + normal.dx * head * 0.6, shaftEnd.dy + normal.dy * head * 0.6)
      ..lineTo(shaftEnd.dx - normal.dx * head * 0.6, shaftEnd.dy - normal.dy * head * 0.6)
      ..close();
    canvas.drawPath(path, Paint()..color = arrow.color);
  }

  void _centered(Canvas canvas, String text, TextStyle style, Offset center) {
    final painter = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
  }

  void _text(Canvas canvas, String text, double size, Color color, {required Offset topLeft}) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontSize: size, color: color, fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, topLeft);
  }

  @override
  bool shouldRepaint(_BoardPainter old) =>
      old.fen != fen ||
      old.flipped != flipped ||
      old.arrows != arrows ||
      old.slides != slides ||
      old.progress != progress ||
      old.highlight != highlight;
}
