import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/neu_shadows.dart';
import 'neu_button.dart';
import 'neu_icon_button.dart';
import 'neu_inset.dart';
import 'neu_surface.dart';

class NeuQuestionGrid {
  NeuQuestionGrid._();

  static Future<void> show(
    BuildContext context, {
    required int total,
    required Set<int> answeredIndexes,
    required int currentIndex,
    required ValueChanged<int> onSelect,
    required VoidCallback onFinish,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (sheetContext) {
        return _QuestionGridSheet(
          total: total,
          answeredIndexes: answeredIndexes,
          currentIndex: currentIndex,
          onSelect: (index) {
            Navigator.of(sheetContext).pop();
            onSelect(index);
          },
          onFinish: () {
            Navigator.of(sheetContext).pop();
            onFinish();
          },
        );
      },
    );
  }
}

class _QuestionGridSheet extends StatelessWidget {
  const _QuestionGridSheet({
    required this.total,
    required this.answeredIndexes,
    required this.currentIndex,
    required this.onSelect,
    required this.onFinish,
  });

  final int total;
  final Set<int> answeredIndexes;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final answered = answeredIndexes.length;
    final unanswered = total - answered;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.xl),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: palette.surfaceDeep,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text('Daftar Soal', style: textTheme.titleLarge),
                  ),
                  NeuIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Tutup daftar soal',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: <Widget>[
                  _LegendDot(color: palette.accent, label: 'Terjawab'),
                  _LegendDot(color: palette.textMuted, label: 'Belum'),
                  _LegendDot(
                    color: palette.accent,
                    label: 'Sedang dibuka',
                    outlined: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      const spacing = 10.0;
                      final cellSize =
                          ((constraints.maxWidth - spacing * 4) / 5).clamp(
                            44.0,
                            48.0,
                          );
                      return Wrap(
                        spacing: spacing,
                        runSpacing: spacing,
                        children: <Widget>[
                          for (var index = 0; index < total; index++)
                            _GridCell(
                              number: index + 1,
                              size: cellSize,
                              isCurrent: index == currentIndex,
                              isAnswered: answeredIndexes.contains(index),
                              onTap: () => onSelect(index),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Terjawab $answered · Belum $unanswered',
                textAlign: TextAlign.center,
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              NeuButton(
                label: 'Selesai',
                icon: Icons.flag_rounded,
                variant: NeuButtonVariant.primary,
                expand: true,
                onPressed: onFinish,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({
    required this.number,
    required this.size,
    required this.isCurrent,
    required this.isAnswered,
    required this.onTap,
  });

  final int number;
  final double size;
  final bool isCurrent;
  final bool isAnswered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final text = Text(
      number.toString(),
      style: textTheme.labelLarge?.copyWith(
        color: isAnswered ? palette.onAccent : palette.textSecondary,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );

    return Semantics(
      button: true,
      selected: isCurrent,
      label: 'Soal $number, ${isAnswered ? 'terjawab' : 'belum dijawab'}',
      child: GestureDetector(
        onTap: onTap,
        child: isCurrent
            ? SizedBox(
                width: size,
                height: size,
                child: NeuInset(
                  radius: AppRadius.xs,
                  depth: NeuDepth.insetSm,
                  border: Border.all(color: palette.accent, width: 2),
                  child: Center(child: text),
                ),
              )
            : isAnswered
            ? NeuSurface(
                width: size,
                height: size,
                radius: AppRadius.xs,
                depth: NeuDepth.sm,
                color: palette.accent,
                child: Center(child: text),
              )
            : NeuSurface(
                width: size,
                height: size,
                radius: AppRadius.xs,
                depth: NeuDepth.sm,
                child: Center(child: text),
              ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({
    required this.color,
    required this.label,
    this.outlined = false,
  });

  final Color color;
  final String label;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: outlined ? palette.background : color,
            border: outlined ? Border.all(color: color, width: 2) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
