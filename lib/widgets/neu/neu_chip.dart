import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/neu_shadows.dart';
import 'neu_pressable.dart';
import 'neu_surface.dart';

class NeuChip extends StatelessWidget {
  const NeuChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
    this.semanticLabel,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel ?? label,
      child: NeuPressable(
        onTap: onTap,
        semanticLabel: semanticLabel ?? label,
        builder: (context, pressed) {
          return NeuSurface(
            depth: selected || pressed ? NeuDepth.insetSm : NeuDepth.sm,
            radius: AppRadius.pill,
            color: selected || pressed ? palette.surfaceDeep : palette.surface,
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (selected) ...<Widget>[
                  Icon(Icons.check_rounded, size: 16, color: palette.accent),
                  const SizedBox(width: 6),
                ] else if (icon != null) ...<Widget>[
                  Icon(icon, size: 16, color: palette.textSecondary),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: selected ? palette.accent : palette.textSecondary,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Kapsul neumorphic non-interaktif (mis. "Tanpa timer").
class NeuStaticPill extends StatelessWidget {
  const NeuStaticPill({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.depth = NeuDepth.sm,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final NeuDepth depth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final foreground = color ?? palette.textSecondary;

    return NeuSurface(
      depth: depth,
      radius: AppRadius.pill,
      color: palette.surface,
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 16, color: foreground),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
