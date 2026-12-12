import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/neu_shadows.dart';
import 'neu_pressable.dart';
import 'neu_surface.dart';

class NeuIconButton extends StatelessWidget {
  const NeuIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.color,
    this.size = AppSpacing.iconButtonSize,
    this.iconSize = 22,
    this.semanticLabel,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;
  final double size;
  final double iconSize;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onPressed != null;
    final iconColor = color ?? palette.textPrimary;

    return Tooltip(
      message: tooltip,
      child: NeuPressable(
        onTap: onPressed,
        semanticLabel: semanticLabel ?? tooltip,
        builder: (context, pressed) {
          return Opacity(
            opacity: enabled ? 1 : 0.45,
            child: NeuSurface(
              depth: pressed ? NeuDepth.insetSm : NeuDepth.sm,
              radius: size / 2,
              color: pressed ? palette.surfaceDeep : palette.surface,
              width: size,
              height: size,
              child: Center(
                child: Icon(
                  icon,
                  size: iconSize,
                  color: enabled ? iconColor : palette.textMuted,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
