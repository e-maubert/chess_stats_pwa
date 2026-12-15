import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/opening_replay_service.dart';
import 'chess_board_view.dart';

/// Petit échiquier qui joue tout seul, en boucle, les premiers coups d'une
/// ouverture ([line], SAN) depuis la position de départ : pour reconnaître
/// d'un coup d'œil une ouverture dont le nom ne parle pas. Sans boutons
/// (les diapositives du bilan gardent les appuis pour avancer).
class OpeningLineBoard extends StatefulWidget {
  final List<String> line;
  final bool flipped;
  final String? semanticLabel;

  const OpeningLineBoard({super.key, required this.line, this.flipped = false, this.semanticLabel});

  /// Glissement d'une pièce, pause entre deux coups, arrêt sur la position
  /// de départ puis sur la position finale avant de recommencer.
  static const Duration slideDuration = Duration(milliseconds: 350);
  static const Duration pauseBetweenMoves = Duration(milliseconds: 450);
  static const Duration startPause = Duration(milliseconds: 700);
  static const Duration endPause = Duration(milliseconds: 2200);

  @override
  State<OpeningLineBoard> createState() => _OpeningLineBoardState();
}

class _OpeningLineBoardState extends State<OpeningLineBoard> with SingleTickerProviderStateMixin {
  late List<ReplayStep> _steps;
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: OpeningLineBoard.slideDuration);

  /// Coups joués (0 = position de départ).
  int _index = 0;
  ReplayStep? _sliding;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(OpeningLineBoard old) {
    super.didUpdateWidget(old);
    if (old.line.join(' ') != widget.line.join(' ')) _start();
  }

  void _start() {
    _timer?.cancel();
    _controller.stop();
    _sliding = null;
    _steps = OpeningReplayService.replay(widget.line);
    _index = 0;
    if (_steps.isNotEmpty) _timer = Timer(OpeningLineBoard.startPause, _tick);
  }

  void _tick() {
    if (!mounted) return;
    if (_index >= _steps.length) {
      setState(() => _index = 0);
      _timer = Timer(OpeningLineBoard.startPause, _tick);
      return;
    }
    final step = _steps[_index];
    setState(() => _sliding = step);
    _controller.forward(from: 0).whenCompleteOrCancel(() {
      if (!mounted || _sliding != step) return;
      setState(() {
        _sliding = null;
        _index++;
      });
      _timer = Timer(
        _index >= _steps.length ? OpeningLineBoard.endPause : OpeningLineBoard.pauseBetweenMoves,
        _tick,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final sliding = _sliding;
        if (sliding != null) {
          return ChessBoardView(
            fen: sliding.fenBefore,
            flipped: widget.flipped,
            slides: sliding.slides,
            progress: _controller.value,
            highlight: sliding.ply > 0 ? _steps[sliding.ply - 1].move : null,
            semanticLabel: widget.semanticLabel,
          );
        }
        return ChessBoardView(
          fen: _index == 0 ? OpeningReplayService.startFen : _steps[_index - 1].fenAfter,
          flipped: widget.flipped,
          highlight: _index > 0 ? _steps[_index - 1].move : null,
          semanticLabel: widget.semanticLabel,
        );
      },
    );
  }
}
