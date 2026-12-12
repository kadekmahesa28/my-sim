import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../logic/question_validator.dart';
import '../models/question.dart';
import '../models/route_args.dart';
import '../providers/question_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/neu/neu_button.dart';
import '../widgets/neu/neu_dialog.dart';
import '../widgets/neu/neu_dropdown.dart';
import '../widgets/neu/neu_segmented.dart';
import '../widgets/neu/neu_snackbar.dart';
import '../widgets/neu/neu_text_field.dart';
import '../widgets/neu/neu_top_bar.dart';

class QuestionFormScreen extends StatefulWidget {
  const QuestionFormScreen({super.key, required this.args});

  final QuestionFormArgs args;

  @override
  State<QuestionFormScreen> createState() => _QuestionFormScreenState();
}

class _QuestionFormScreenState extends State<QuestionFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _categoryKey = GlobalKey();
  final GlobalKey _questionKey = GlobalKey();
  final List<GlobalKey> _optionKeys = List<GlobalKey>.generate(
    4,
    (_) => GlobalKey(),
  );
  final GlobalKey _optionsSectionKey = GlobalKey();
  final GlobalKey _correctKey = GlobalKey();
  final GlobalKey _explanationKey = GlobalKey();

  late final TextEditingController _questionController;
  late final List<TextEditingController> _optionControllers;
  late final TextEditingController _explanationController;

  QuestionCategory? _category;
  int? _correctIndex;
  String? _optionsError;
  String? _correctError;
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  bool _dirty = false;
  bool _saving = false;

  bool get _isEditing => widget.args.question != null;

  static const List<String> _optionLabels = <String>['A', 'B', 'C', 'D'];

  @override
  void initState() {
    super.initState();
    final question = widget.args.question;
    _questionController = TextEditingController(text: question?.text ?? '');
    _optionControllers = List<TextEditingController>.generate(4, (index) {
      return TextEditingController(text: question?.options[index] ?? '');
    });
    _explanationController = TextEditingController(
      text: question?.explanation ?? '',
    );
    _category = question?.category ?? widget.args.initialCategory;
    _correctIndex = question?.correctIndex;
  }

  @override
  void dispose() {
    _questionController.dispose();
    for (final controller in _optionControllers) {
      controller.dispose();
    }
    _explanationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (_dirty) return;
    setState(() => _dirty = true);
  }

  void _onOptionChanged(int index, String value) {
    _markDirty();
    if (_optionsError != null) {
      setState(() => _optionsError = null);
    }
  }

  List<String> get _trimmedOptions =>
      _optionControllers.map((controller) => controller.text.trim()).toList();

  GlobalKey? _firstErrorKey() {
    if (QuestionValidator.validateCategory(_category) != null) {
      return _categoryKey;
    }
    if (QuestionValidator.validateQuestionText(_questionController.text) !=
        null) {
      return _questionKey;
    }
    for (var index = 0; index < 4; index++) {
      if (QuestionValidator.validateOption(
            _optionControllers[index].text,
            _optionLabels[index],
          ) !=
          null) {
        return _optionKeys[index];
      }
    }
    if (QuestionValidator.validateOptionsUnique(_trimmedOptions) != null) {
      return _optionsSectionKey;
    }
    if (QuestionValidator.validateCorrectIndex(_correctIndex) != null) {
      return _correctKey;
    }
    if (QuestionValidator.validateExplanation(_explanationController.text) !=
        null) {
      return _explanationKey;
    }
    return null;
  }

  void _scrollToFirstError() {
    final key = _firstErrorKey();
    if (key == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final targetContext = key.currentContext;
      if (targetContext == null) return;
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        alignment: 0.1,
      );
    });
  }

  Future<void> _save() async {
    if (_saving) return;

    final formValid = _formKey.currentState?.validate() ?? false;
    final options = _trimmedOptions;
    final allOptionsFilled = options.every((option) => option.isNotEmpty);
    final uniqueError = allOptionsFilled
        ? QuestionValidator.validateOptionsUnique(options)
        : null;
    final correctError = QuestionValidator.validateCorrectIndex(_correctIndex);

    setState(() {
      _optionsError = uniqueError;
      _correctError = correctError;
      _autovalidateMode = AutovalidateMode.onUserInteraction;
    });

    if (!formValid || uniqueError != null || correctError != null) {
      _scrollToFirstError();
      return;
    }

    final provider = context.read<QuestionProvider>();
    final now = DateTime.now();
    final existing = widget.args.question;
    final question = Question(
      id: existing?.id,
      text: _questionController.text.trim(),
      options: options,
      correctIndex: _correctIndex!,
      category: _category!,
      explanation: _explanationController.text.trim(),
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    setState(() => _saving = true);
    final success = existing == null
        ? await provider.add(question)
        : await provider.update(question);
    if (!mounted) return;
    setState(() => _saving = false);

    if (success) {
      _dirty = false;
      showNeuSnackBar(
        context,
        existing == null ? 'Soal ditambahkan.' : 'Soal diperbarui.',
        kind: NeuSnackKind.success,
      );
      Navigator.of(context).pop();
    } else {
      showNeuSnackBar(
        context,
        provider.errorMessage ?? 'Gagal menyimpan soal.',
        kind: NeuSnackKind.danger,
      );
    }
  }

  Future<bool> _confirmDiscard() async {
    return showNeuConfirmDialog(
      context,
      title: 'Buang perubahan?',
      message: 'Perubahan yang belum disimpan akan hilang.',
      confirmLabel: 'Buang',
      icon: Icons.warning_amber_rounded,
      destructive: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final saveBar = SafeArea(
      top: false,
      child: Container(
        color: palette.background,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          10,
          AppSpacing.screenPadding,
          16,
        ),
        child: NeuButton(
          label: 'Simpan Soal',
          icon: Icons.save_rounded,
          variant: NeuButtonVariant.primary,
          expand: true,
          loading: _saving,
          onPressed: _saving ? null : _save,
        ),
      ),
    );

    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _saving) return;
        final navigator = Navigator.of(context);
        final discard = await _confirmDiscard();
        if (!discard || !mounted) return;
        setState(() => _dirty = false);
        navigator.pop();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              NeuTopBar(title: _isEditing ? 'Edit Soal' : 'Tambah Soal'),
              Expanded(
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      8,
                      AppSpacing.screenPadding,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          key: _categoryKey,
                          child: NeuDropdown(
                            label: 'Kategori',
                            value: _category,
                            hint: 'Pilih kategori',
                            autovalidateMode: _autovalidateMode,
                            validator: QuestionValidator.validateCategory,
                            onChanged: (value) {
                              setState(() => _category = value);
                              _markDirty();
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          key: _questionKey,
                          child: NeuTextField(
                            label: 'Pertanyaan',
                            hint: 'Tulis pertanyaan…',
                            controller: _questionController,
                            minLines: 3,
                            maxLines: 6,
                            maxLength: 400,
                            autovalidateMode: _autovalidateMode,
                            validator: QuestionValidator.validateQuestionText,
                            onChanged: (_) => _markDirty(),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Pilihan Jawaban',
                          style: textTheme.titleMedium,
                          key: _optionsSectionKey,
                        ),
                        const SizedBox(height: 12),
                        for (var index = 0; index < 4; index++) ...<Widget>[
                          Container(
                            key: _optionKeys[index],
                            child: NeuTextField(
                              label: _optionLabels[index],
                              hint: 'Tulis pilihan ${_optionLabels[index]}…',
                              controller: _optionControllers[index],
                              autovalidateMode: _autovalidateMode,
                              validator: (value) =>
                                  QuestionValidator.validateOption(
                                    value,
                                    _optionLabels[index],
                                  ),
                              onChanged: (value) =>
                                  _onOptionChanged(index, value),
                            ),
                          ),
                          if (index < 3) const SizedBox(height: 14),
                        ],
                        if (_optionsError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8, left: 4),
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
                                    _optionsError!,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: palette.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 20),
                        Container(
                          key: _correctKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  'Kunci Jawaban',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: palette.textSecondary,
                                  ),
                                ),
                              ),
                              NeuSegmented(
                                selectedIndex: _correctIndex,
                                labels: _optionLabels,
                                onChanged: (value) {
                                  setState(() {
                                    _correctIndex = value;
                                    _correctError = null;
                                  });
                                  _markDirty();
                                },
                              ),
                              if (_correctError != null)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 6,
                                    left: 4,
                                  ),
                                  child: Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.error_rounded,
                                        size: 16,
                                        color: palette.danger,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        _correctError!,
                                        style: textTheme.bodySmall?.copyWith(
                                          color: palette.danger,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          key: _explanationKey,
                          child: NeuTextField(
                            label: 'Pembahasan',
                            hint: 'Tulis penjelasan jawaban…',
                            controller: _explanationController,
                            minLines: 3,
                            maxLines: 6,
                            maxLength: 500,
                            autovalidateMode: _autovalidateMode,
                            validator: QuestionValidator.validateExplanation,
                            onChanged: (_) => _markDirty(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              saveBar,
            ],
          ),
        ),
      ),
    );
  }
}
