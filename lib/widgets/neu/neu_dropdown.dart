import 'package:material_ui/material_ui.dart';

import '../../models/question.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/neu_shadows.dart';
import '../category_chip.dart';
import 'neu_inset.dart';

class NeuDropdown extends StatefulWidget {
  const NeuDropdown({
    super.key,
    required this.label,
    this.value,
    required this.onChanged,
    this.validator,
    this.hint = 'Pilih kategori',
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  final String label;
  final QuestionCategory? value;
  final ValueChanged<QuestionCategory?> onChanged;
  final FormFieldValidator<QuestionCategory>? validator;
  final String hint;
  final AutovalidateMode autovalidateMode;

  @override
  State<NeuDropdown> createState() => _NeuDropdownState();
}

class _NeuDropdownState extends State<NeuDropdown> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocus);
  }

  void _onFocus() {
    if (!mounted) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return FormField<QuestionCategory>(
      initialValue: widget.value,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (field) {
        final error = field.errorText;
        final selected = field.value;
        final borderColor = error != null
            ? palette.danger
            : _focused
            ? palette.accent
            : Colors.transparent;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                widget.label,
                style: textTheme.labelMedium?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ),
            NeuInset(
              radius: AppRadius.md,
              depth: NeuDepth.insetMd,
              border: Border.all(color: borderColor, width: 1.5),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: AppSpacing.primaryButtonHeight,
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<QuestionCategory>(
                      value: selected,
                      isExpanded: true,
                      isDense: true,
                      focusNode: _focusNode,
                      hint: Text(
                        widget.hint,
                        style: textTheme.bodyLarge?.copyWith(
                          color: palette.textMuted,
                        ),
                      ),
                      icon: Icon(
                        Icons.expand_more_rounded,
                        color: palette.textSecondary,
                      ),
                      dropdownColor: palette.background,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      menuMaxHeight: 320,
                      style: textTheme.bodyLarge,
                      items: <DropdownMenuItem<QuestionCategory>>[
                        for (final category in QuestionCategory.values)
                          DropdownMenuItem<QuestionCategory>(
                            value: category,
                            child: Row(
                              children: <Widget>[
                                Icon(
                                  categoryIcon(category),
                                  size: 20,
                                  color: palette.categoryColor(category),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  category.label,
                                  style: textTheme.bodyLarge,
                                ),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        field.didChange(value);
                        widget.onChanged(value);
                      },
                    ),
                  ),
                ),
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.error_rounded, size: 16, color: palette.danger),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        error,
                        style: textTheme.bodySmall?.copyWith(
                          color: palette.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
