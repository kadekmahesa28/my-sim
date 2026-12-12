import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/neu_shadows.dart';
import 'neu_inset.dart';

/// Dasar semua komponen neumorphism.
class NeuSurface extends StatelessWidget {
  const NeuSurface({
    super.key,
    required this.child,
    this.depth = NeuDepth.md,
    this.radius = 24,
    this.padding,
    this.color,
    this.border,
    this.shadows,
    this.width,
    this.height,
  });

  final Widget child;
  final NeuDepth depth;
  final double radius;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final BoxBorder? border;
  final List<BoxShadow>? shadows;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    if (depth.isInset) {
      return SizedBox(
        width: width,
        height: height,
        child: NeuInset(
          depth: depth,
          radius: radius,
          color: color,
          border: border is Border ? border! as Border : null,
          padding: padding,
          child: child,
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        borderRadius: BorderRadius.circular(radius),
        border: border,
        boxShadow: shadows ?? raised(palette, depth),
      ),
      child: child,
    );
  }
}
