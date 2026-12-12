import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/neu_shadows.dart';
import 'inner_shadow_painter.dart';
import 'neu_inset.dart';
import 'neu_pressable.dart';

enum NeuOptionState { normal, selected, correct, wrong, key, inactive }

class NeuOptionTile extends StatelessWidget {
  const NeuOptionTile({
    super.key,
    required this.label,
    required this.text,
    this.state = NeuOptionState.normal,
    this.onTap,
    this.caption,
    this.compact = false,
  });

  final String label;
  final String text;
  final NeuOptionState state;
  final VoidCallback? onTap;
  final String? caption;
  final bool compact;

  bool get _isFilledLetter {
    return state == NeuOptionState.selected ||
        state == NeuOptionState.correct ||
        state == NeuOptionState.wrong ||
        state == NeuOptionState.key;
  }

  Color _letterBackground(NeuPalette palette) {
    return switch (state) {
      NeuOptionState.selected => palette.accent,
      NeuOptionState.correct => palette.success,
      NeuOptionState.wrong => palette.danger,
      NeuOptionState.key => palette.success,
      _ => palette.surfaceDeep,
    };
  }

  Color _letterForeground(NeuPalette palette, Brightness brightness) {
    if (!_isFilledLetter) return palette.textSecondary;
    if (state == NeuOptionState.selected) return palette.onAccent;
    return brightness == Brightness.dark ? palette.background : Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final brightness = Theme.of(context).brightness;

    final (background, borderColor, borderWidth) = switch (state) {
      NeuOptionState.selected => (palette.surfaceDeep, palette.accent, 2.0),
      NeuOptionState.correct => (palette.successSoft, palette.success, 2.0),
      NeuOptionState.wrong => (palette.dangerSoft, palette.danger, 2.0),
      NeuOptionState.key => (palette.surface, palette.success, 1.5),
      _ => (palette.surface, Colors.transparent, 0.0),
    };

    final icon = switch (state) {
      NeuOptionState.selected => Icons.radio_button_checked_rounded,
      NeuOptionState.correct => Icons.check_circle_rounded,
      NeuOptionState.wrong => Icons.cancel_rounded,
      NeuOptionState.key => Icons.check_circle_rounded,
      _ => null,
    };

    final statusColor = switch (state) {
      NeuOptionState.correct || NeuOptionState.key => palette.success,
      NeuOptionState.wrong => palette.danger,
      NeuOptionState.selected => palette.accent,
      _ => palette.textSecondary,
    };

    final effectiveCaption = caption;

    Widget visual({required bool pressed}) {
      final insetToggle =
          pressed ||
          state == NeuOptionState.selected ||
          state == NeuOptionState.correct ||
          state == NeuOptionState.wrong;
      final effectiveBackground = pressed
          ? palette.surfaceDeep
          : state == NeuOptionState.inactive
          ? palette.background
          : background;
      final shadows = state == NeuOptionState.key && !insetToggle
          ? raised(palette, NeuDepth.sm)
          : state == NeuOptionState.normal && !insetToggle
          ? raised(palette, NeuDepth.md)
          : const <BoxShadow>[];

      final borderRadius = BorderRadius.circular(AppRadius.md);
      final content = Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          _LetterCircle(
            label: label,
            filled: _isFilledLetter,
            background: _letterBackground(palette),
            foreground: _letterForeground(palette, brightness),
            filledBackground: state == NeuOptionState.key
                ? palette.success
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  text,
                  style: textTheme.bodyMedium?.copyWith(
                    color: state == NeuOptionState.inactive
                        ? palette.textSecondary
                        : palette.textPrimary,
                  ),
                ),
                if (effectiveCaption != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      effectiveCaption,
                      style: textTheme.bodySmall?.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (icon != null) ...<Widget>[
            const SizedBox(width: 8),
            Icon(icon, size: 22, color: statusColor),
          ],
        ],
      );

      return Opacity(
        opacity: state == NeuOptionState.inactive ? 0.7 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: effectiveBackground,
            borderRadius: borderRadius,
            border: borderWidth > 0 && !pressed
                ? Border.all(color: borderColor, width: borderWidth)
                : null,
            boxShadow: shadows,
          ),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: Stack(
              children: <Widget>[
                if (insetToggle)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: InnerShadowPainter(
                          palette: palette,
                          depth: NeuDepth.insetMd,
                          radius: AppRadius.md,
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: EdgeInsets.all(compact ? 12 : 16),
                  child: content,
                ),
              ],
            ),
          ),
        ),
      );
    }

    final semanticCaption = switch (state) {
      NeuOptionState.selected => 'terpilih',
      NeuOptionState.correct => 'benar',
      NeuOptionState.wrong => 'salah',
      NeuOptionState.key => 'kunci jawaban',
      NeuOptionState.inactive => 'tidak aktif',
      NeuOptionState.normal => 'belum dipilih',
    };

    final content = onTap == null
        ? visual(pressed: false)
        : NeuPressable(
            onTap: onTap,
            semanticLabel: 'Pilihan $label: $text, $semanticCaption',
            builder: (context, pressed) => visual(pressed: pressed),
          );

    return Semantics(
      container: true,
      selected: state == NeuOptionState.selected,
      label: 'Pilihan $label: $text, $semanticCaption',
      child: ExcludeSemantics(child: content),
    );
  }
}

class _LetterCircle extends StatelessWidget {
  const _LetterCircle({
    required this.label,
    required this.filled,
    required this.background,
    required this.foreground,
    this.filledBackground,
  });

  final String label;
  final bool filled;
  final Color background;
  final Color foreground;
  final Color? filledBackground;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    if (!filled) {
      return SizedBox(
        width: 36,
        height: 36,
        child: NeuInset(
          radius: 18,
          depth: NeuDepth.insetSm,
          child: Center(
            child: Text(
              label,
              style: textTheme.labelLarge?.copyWith(color: foreground),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: filledBackground ?? background,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          label,
          style: textTheme.labelLarge?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
