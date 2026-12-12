import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/neu_shadows.dart';
import 'neu_inset.dart';

class NeuSegmented extends StatelessWidget {
  const NeuSegmented({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
    this.labels = const <String>['A', 'B', 'C', 'D'],
  });

  final int? selectedIndex;
  final ValueChanged<int>? onChanged;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuInset(
      radius: AppRadius.pill,
      depth: NeuDepth.insetMd,
      padding: const EdgeInsets.all(4),
      child: SizedBox(
        height: 44,
        child: Row(
          children: <Widget>[
            for (var index = 0; index < labels.length; index++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Semantics(
                    button: true,
                    selected: selectedIndex == index,
                    label: 'Kunci jawaban ${labels[index]}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onChanged == null ? null : () => onChanged!(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        curve: Curves.easeOut,
                        decoration: BoxDecoration(
                          color: selectedIndex == index
                              ? palette.accent
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                          boxShadow: selectedIndex == index
                              ? raised(palette, NeuDepth.sm)
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            labels[index],
                            style: textTheme.labelLarge?.copyWith(
                              color: selectedIndex == index
                                  ? palette.onAccent
                                  : palette.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
