import 'package:material_ui/material_ui.dart';

/// Appelle [onVisible] la première fois que cet endroit de la page est à
/// l'écran (au premier affichage ou en faisant défiler la page).
class VisibilityTrigger extends StatefulWidget {
  final VoidCallback onVisible;

  const VisibilityTrigger({super.key, required this.onVisible});

  @override
  State<VisibilityTrigger> createState() => _VisibilityTriggerState();
}

class _VisibilityTriggerState extends State<VisibilityTrigger> {
  ScrollPosition? _position;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    _position?.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (_done || !mounted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top >= 0 && top < MediaQuery.sizeOf(context).height) {
      _done = true;
      _position?.removeListener(_check);
      widget.onVisible();
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
