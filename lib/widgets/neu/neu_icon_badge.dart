import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/neu_shadows.dart';
import 'neu_surface.dart';

class NeuIconBadge extends StatelessWidget {
  const NeuIconBadge({
    super.key,
    required this.icon,
    this.color,
    this.size = 44,
    this.iconSize = 24,
    this.depth = NeuDepth.sm,
  });

  final IconData icon;
  final Color? color;
  final double size;
  final double iconSize;
  final NeuDepth depth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return NeuSurface(
      depth: depth,
      radius: size / 2,
      width: size,
      height: size,
      child: Center(
        child: Icon(icon, size: iconSize, color: color ?? palette.accent),
      ),
    );
  }
}
