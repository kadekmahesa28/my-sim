import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/neu_shadows.dart';

/// Menggambar bayangan inset (cekung) tanpa package tambahan.
/// Gelap digeser (+o,+o) sehingga muncul di kiri-atas; terang digeser
/// (-o,-o) sehingga muncul di kanan-bawah.
class InnerShadowPainter extends CustomPainter {
  const InnerShadowPainter({
    required this.palette,
    required this.depth,
    required this.radius,
  });

  final NeuPalette palette;
  final NeuDepth depth;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    if (!depth.isInset || depth == NeuDepth.flat) return;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final offset = depth.offset;
    final sigma = depth.blur * 0.57735 + 0.5;

    canvas.save();
    canvas.clipRRect(rrect);
    _drawShadow(
      canvas: canvas,
      size: size,
      rrect: rrect,
      shift: Offset(offset, offset),
      color: palette.shadowDark,
      sigma: sigma,
    );
    _drawShadow(
      canvas: canvas,
      size: size,
      rrect: rrect,
      shift: Offset(-offset, -offset),
      color: palette.shadowLight,
      sigma: sigma,
    );
    canvas.restore();
  }

  void _drawShadow({
    required Canvas canvas,
    required Size size,
    required RRect rrect,
    required Offset shift,
    required Color color,
    required double sigma,
  }) {
    final bounds = (Offset.zero & size).inflate(depth.blur * 3 + depth.offset);
    final outer = Path()..addRect(bounds.inflate(depth.offset + 2));
    final hole = Path()..addRRect(rrect.shift(shift));
    final path = Path.combine(PathOperation.difference, outer, hole);
    final paint = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(InnerShadowPainter oldDelegate) {
    return oldDelegate.palette != palette ||
        oldDelegate.depth != depth ||
        oldDelegate.radius != radius;
  }
}
