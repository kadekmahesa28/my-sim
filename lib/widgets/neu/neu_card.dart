import 'package:material_ui/material_ui.dart';

import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/neu_shadows.dart';
import 'neu_pressable.dart';
import 'neu_surface.dart';

class NeuCard extends StatelessWidget {
  const NeuCard({
    super.key,
    required this.child,
    this.depth = NeuDepth.md,
    this.radius = AppRadius.lg,
    this.padding = const EdgeInsets.all(AppSpacing.cardPadding),
    this.accentStripe,
    this.onTap,
    this.onLongPress,
    this.color,
    this.semanticLabel,
  });

  final Widget child;
  final NeuDepth depth;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? accentStripe;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? color;
  final String? semanticLabel;

  Widget _buildContent(Color? paletteSurface) {
    final content = Padding(padding: padding, child: child);
    final rounded = BorderRadius.circular(radius);

    return ClipRRect(
      borderRadius: rounded,
      child: Stack(
        children: <Widget>[
          content,
          if (accentStripe != null)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 3,
              child: ColoredBox(color: accentStripe!),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (onTap == null && onLongPress == null) {
      return NeuSurface(
        depth: depth,
        radius: radius,
        color: color,
        child: _buildContent(color),
      );
    }

    return NeuPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel,
      builder: (context, pressed) {
        return NeuSurface(
          depth: pressed ? NeuDepth.insetMd : depth,
          radius: radius,
          color: color,
          child: _buildContent(color),
        );
      },
    );
  }
}
