import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/neu_shadows.dart';
import 'inner_shadow_painter.dart';

/// Wadah cekung: tempat input, track progress, dan state terpilih.
class NeuInset extends StatelessWidget {
  const NeuInset({
    super.key,
    required this.child,
    this.radius = 16,
    this.depth = NeuDepth.insetMd,
    this.color,
    this.border,
    this.padding,
    this.width,
    this.height,
  });

  final Widget child;
  final double radius;
  final NeuDepth depth;
  final Color? color;
  final Border? border;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final borderRadius = BorderRadius.circular(radius);

    return SizedBox(
      width: width,
      height: height,
      child: Container(
        decoration: BoxDecoration(
          color: color ?? palette.surfaceDeep,
          borderRadius: borderRadius,
        ),
        foregroundDecoration: border == null
            ? null
            : BoxDecoration(border: border, borderRadius: borderRadius),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: CustomPaint(
            foregroundPainter: InnerShadowPainter(
              palette: palette,
              depth: depth,
              radius: radius,
            ),
            child: padding == null
                ? child
                : Padding(padding: padding!, child: child),
          ),
        ),
      ),
    );
  }
}
