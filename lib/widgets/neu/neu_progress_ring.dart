import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../logic/formatters.dart';
import '../../theme/app_colors.dart';
import '../../theme/neu_shadows.dart';
import 'neu_surface.dart';

class NeuProgressRing extends StatelessWidget {
  const NeuProgressRing({
    super.key,
    required this.percent,
    this.size = 180,
    this.color,
    this.semanticsLabel,
  });

  final double percent;
  final double size;
  final Color? color;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final value = percent.clamp(0.0, 100.0);
    final ringColor = color ?? (value >= 70 ? palette.success : palette.danger);
    final strokeWidth = size >= 140
        ? 14.0
        : size >= 90
        ? 10.0
        : size * 0.14;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final centerStyle = TextStyle(
      fontFamily: 'Plus Jakarta Sans',
      fontSize: size >= 160
          ? 48
          : size >= 100
          ? 34
          : size * 0.34,
      fontWeight: FontWeight.w800,
      height: 1.05,
      color: palette.textPrimary,
      fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
    );

    return Semantics(
      label: semanticsLabel ?? 'Skor ${formatPercent(value)}',
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: NeuSurface(
            depth: size < 80 ? NeuDepth.sm : NeuDepth.lg,
            radius: size / 2,
            child: Padding(
              padding: EdgeInsets.all(size * 0.075),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: value),
                duration: reduceMotion
                    ? Duration.zero
                    : const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, animatedValue, _) {
                  final text = formatPercent(animatedValue);
                  final withoutPercent = text.substring(0, text.length - 1);

                  return Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _RingPainter(
                            percent: animatedValue / 100,
                            color: ringColor,
                            trackColor: palette.surfaceDeep,
                            highlightColor: palette.shadowLight,
                            shadowColor: palette.shadowDark,
                            strokeWidth: strokeWidth,
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.all(strokeWidth + 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text.rich(
                            TextSpan(
                              text: withoutPercent,
                              style: centerStyle,
                              children: <InlineSpan>[
                                TextSpan(
                                  text: '%',
                                  style: centerStyle.copyWith(
                                    fontSize: centerStyle.fontSize! * 0.5,
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.percent,
    required this.color,
    required this.trackColor,
    required this.highlightColor,
    required this.shadowColor,
    required this.strokeWidth,
  });

  final double percent;
  final Color color;
  final Color trackColor;
  final Color highlightColor;
  final Color shadowColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, trackPaint);

    final insetShadow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = shadowColor.withValues(alpha: 0.45);
    final insetLight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = highlightColor.withValues(alpha: 0.8);
    canvas.drawCircle(
      center.translate(-1.2, -1.2),
      radius + strokeWidth / 2 - 0.75,
      insetShadow,
    );
    canvas.drawCircle(
      center.translate(1.2, 1.2),
      radius - strokeWidth / 2 + 0.75,
      insetLight,
    );

    if (percent <= 0) return;

    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * percent,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.percent != percent ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
