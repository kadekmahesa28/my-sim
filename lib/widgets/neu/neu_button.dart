import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_theme.dart';
import '../../theme/neu_shadows.dart';
import 'neu_pressable.dart';
import 'neu_surface.dart';

enum NeuButtonVariant { primary, secondary, danger, ghost }

class NeuButton extends StatelessWidget {
  const NeuButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = NeuButtonVariant.secondary,
    this.expand = false,
    this.loading = false,
    this.height,
    this.subtitle,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final NeuButtonVariant variant;
  final bool expand;
  final bool loading;
  final double? height;
  final String? subtitle;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onPressed != null && !loading;
    final buttonHeight =
        height ??
        (variant == NeuButtonVariant.primary
            ? AppSpacing.primaryButtonHeight
            : AppSpacing.secondaryButtonHeight);

    final foreground = switch (variant) {
      NeuButtonVariant.primary => palette.onAccent,
      NeuButtonVariant.danger => palette.danger,
      NeuButtonVariant.ghost => palette.accent,
      NeuButtonVariant.secondary => palette.textPrimary,
    };

    return NeuPressable(
      onTap: enabled ? onPressed : null,
      semanticLabel: semanticLabel ?? label,
      builder: (context, pressed) {
        final baseColor = switch (variant) {
          NeuButtonVariant.primary => palette.accent,
          NeuButtonVariant.ghost => Colors.transparent,
          _ => palette.surface,
        };

        final pressedColor = switch (variant) {
          NeuButtonVariant.primary => palette.accent.withValues(alpha: 0.92),
          _ => palette.surfaceDeep,
        };

        final depth = !enabled
            ? NeuDepth.flat
            : pressed
            ? (variant == NeuButtonVariant.ghost
                  ? NeuDepth.insetSm
                  : NeuDepth.insetMd)
            : switch (variant) {
                NeuButtonVariant.primary => NeuDepth.md,
                NeuButtonVariant.secondary => NeuDepth.md,
                NeuButtonVariant.danger => NeuDepth.md,
                NeuButtonVariant.ghost => NeuDepth.flat,
              };

        final shadows = variant == NeuButtonVariant.primary && !pressed
            ? <BoxShadow>[
                BoxShadow(
                  color: Color.alphaBlend(
                    palette.accent.withValues(alpha: 0.30),
                    palette.shadowDark,
                  ),
                  offset: const Offset(6, 6),
                  blurRadius: 14,
                ),
                BoxShadow(
                  color: palette.shadowLight,
                  offset: const Offset(-6, -6),
                  blurRadius: 14,
                ),
              ]
            : null;

        Widget content = Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (icon != null) ...<Widget>[
              Icon(icon, size: 20, color: enabled ? foreground : foreground),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: foreground),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: foreground.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ],
        );

        if (loading) {
          content = Stack(
            alignment: Alignment.center,
            children: <Widget>[
              Opacity(opacity: 0, child: content),
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              ),
            ],
          );
        }

        return Opacity(
          opacity: enabled ? 1 : 0.45,
          child: NeuSurface(
            depth: depth,
            radius: AppRadius.md,
            color: depth.isInset ? pressedColor : baseColor,
            shadows: shadows,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            width: expand ? double.infinity : null,
            height: buttonHeight,
            child: Center(child: content),
          ),
        );
      },
    );
  }
}

/// Teks tabular dipakai pada label yang berubah cepat.
TextStyle tabularTextStyle(TextStyle? style) {
  return (style ?? const TextStyle()).copyWith(fontFeatures: kTabularFigures);
}
