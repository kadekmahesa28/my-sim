import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/neu_shadows.dart';
import 'neu_pressable.dart';
import 'neu_surface.dart';

class NeuFab extends StatelessWidget {
  const NeuFab({
    super.key,
    required this.onPressed,
    this.icon = Icons.add_rounded,
    this.tooltip = 'Tambah',
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Tooltip(
      message: tooltip,
      child: NeuPressable(
        onTap: onPressed,
        semanticLabel: tooltip,
        builder: (context, pressed) {
          return NeuSurface(
            depth: pressed ? NeuDepth.insetMd : NeuDepth.lg,
            radius: 30,
            color: pressed
                ? palette.accent.withValues(alpha: 0.92)
                : palette.accent,
            width: 60,
            height: 60,
            child: Icon(icon, size: 28, color: palette.onAccent),
          );
        },
      ),
    );
  }
}
