import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import 'neu_inset.dart';
import '../../theme/neu_shadows.dart';

class NeuTextField extends StatefulWidget {
  const NeuTextField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.initialValue,
    this.validator,
    this.onChanged,
    this.minLines = 1,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.sentences,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.enabled = true,
    this.maxLength,
    this.leading,
    this.focusNode,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? initialValue;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final int minLines;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final AutovalidateMode autovalidateMode;
  final bool enabled;
  final int? maxLength;
  final Widget? leading;
  final FocusNode? focusNode;

  @override
  State<NeuTextField> createState() => _NeuTextFieldState();
}

class _NeuTextFieldState extends State<NeuTextField> {
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController(text: widget.initialValue);
  late final FocusNode _focusNode = widget.focusNode ?? FocusNode();
  late final bool _ownsController = widget.controller == null;
  late final bool _ownsFocusNode = widget.focusNode == null;
  bool _focused = false;

  bool get _multiline => widget.maxLines > 1 || widget.minLines > 1;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (!mounted) return;
    setState(() => _focused = _focusNode.hasFocus);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    if (_ownsFocusNode) _focusNode.dispose();
    if (_ownsController) _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return FormField<String>(
      initialValue: _controller.text,
      validator: widget.validator,
      autovalidateMode: widget.autovalidateMode,
      builder: (field) {
        final error = field.errorText;
        final borderColor = error != null
            ? palette.danger
            : _focused
            ? palette.accent
            : Colors.transparent;

        return Opacity(
          opacity: widget.enabled ? 1 : 0.55,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (widget.label != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          widget.label!,
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                      if (widget.maxLength != null)
                        AnimatedBuilder(
                          animation: _controller,
                          builder: (context, _) {
                            final length = _controller.text.characters.length;
                            return Text(
                              '$length/${widget.maxLength}',
                              style: textTheme.bodySmall?.copyWith(
                                color: palette.textMuted,
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              NeuInset(
                radius: AppRadius.md,
                depth: NeuDepth.insetMd,
                border: Border.all(color: borderColor, width: 1.5),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: _multiline ? 12 : 0,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.primaryButtonHeight,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        if (widget.leading != null) ...<Widget>[
                          IconTheme(
                            data: IconThemeData(
                              color: palette.textMuted,
                              size: 22,
                            ),
                            child: widget.leading!,
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            enabled: widget.enabled,
                            minLines: widget.minLines,
                            maxLines: widget.maxLines,
                            keyboardType: _multiline
                                ? TextInputType.multiline
                                : widget.keyboardType,
                            textInputAction:
                                widget.textInputAction ??
                                (_multiline
                                    ? TextInputAction.newline
                                    : TextInputAction.done),
                            textCapitalization: widget.textCapitalization,
                            maxLength: widget.maxLength,
                            style: _multiline
                                ? textTheme.bodyMedium
                                : textTheme.bodyLarge,
                            cursorColor: palette.accent,
                            textAlignVertical: _multiline
                                ? TextAlignVertical.top
                                : TextAlignVertical.center,
                            onChanged: (value) {
                              field.didChange(value);
                              widget.onChanged?.call(value);
                            },
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                              errorBorder: InputBorder.none,
                              focusedErrorBorder: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: _multiline ? 4 : 0,
                              ),
                              hintText: widget.hint,
                              hintStyle: textTheme.bodyMedium?.copyWith(
                                color: palette.textMuted,
                              ),
                              counterText: '',
                            ),
                          ),
                        ),
                      ],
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
                      Icon(
                        Icons.error_rounded,
                        size: 16,
                        color: palette.danger,
                      ),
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
          ),
        );
      },
    );
  }
}
