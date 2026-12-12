import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../logic/exam_generator.dart';
import '../logic/exam_rules.dart';
import '../models/question.dart';
import '../models/route_args.dart';
import '../providers/exam_provider.dart';
import '../providers/load_state.dart';
import '../providers/question_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/neu_shadows.dart';
import '../widgets/category_chip.dart';
import '../widgets/neu/neu_button.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_inset.dart';
import '../widgets/neu/neu_snackbar.dart';
import '../widgets/neu/neu_top_bar.dart';
import '../widgets/state_views.dart';

class ExamIntroScreen extends StatefulWidget {
  const ExamIntroScreen({super.key});

  @override
  State<ExamIntroScreen> createState() => _ExamIntroScreenState();
}

class _ExamIntroScreenState extends State<ExamIntroScreen> {
  bool _starting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<QuestionProvider>();
      if (provider.state == LoadState.idle) {
        provider.load();
      }
    });
  }

  void _startExam(QuestionProvider questions) {
    if (_starting) return;
    setState(() => _starting = true);
    final examProvider = context.read<ExamProvider>();

    try {
      examProvider.start(questions.questions);
      Navigator.of(context).pushReplacementNamed(AppRoutes.exam);
    } on InsufficientQuestionsException catch (error) {
      if (!mounted) return;
      setState(() => _starting = false);
      showNeuSnackBar(context, error.toString(), kind: NeuSnackKind.danger);
    } catch (_) {
      if (!mounted) return;
      setState(() => _starting = false);
      showNeuSnackBar(
        context,
        'Simulasi gagal dimulai. Coba lagi.',
        kind: NeuSnackKind.danger,
      );
    }
  }

  void _addQuestion(QuestionCategory category) {
    Navigator.of(context).pushNamed(
      AppRoutes.questionForm,
      arguments: QuestionFormArgs(initialCategory: category),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuestionProvider>();
    final readiness = provider.readiness;
    final loaded = provider.state == LoadState.loaded;
    final canStart = loaded && readiness.canStart;
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const NeuTopBar(title: 'Persiapan Ujian'),
            Expanded(
              child:
                  provider.state == LoadState.loading &&
                      provider.questions.isEmpty
                  ? const LoadingView()
                  : provider.state == LoadState.error &&
                        provider.questions.isEmpty
                  ? ErrorView(
                      message:
                          provider.errorMessage ?? 'Gagal memuat bank soal.',
                      onRetry: provider.load,
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        8,
                        AppSpacing.screenPadding,
                        AppSpacing.xl,
                      ),
                      children: <Widget>[
                        NeuCard(
                          child: Column(
                            children: <Widget>[
                              Container(
                                width: 88,
                                height: 88,
                                decoration: BoxDecoration(
                                  color: palette.surface,
                                  shape: BoxShape.circle,
                                  boxShadow: raised(palette, NeuDepth.md),
                                ),
                                child: Icon(
                                  Icons.assignment_rounded,
                                  size: 40,
                                  color: palette.accent,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Simulasi Ujian Teori SIM',
                                textAlign: TextAlign.center,
                                style: textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.cardGap),
                        NeuCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text('Aturan', style: textTheme.titleMedium),
                              const SizedBox(height: 12),
                              _RuleRow(
                                icon: Icons.quiz_rounded,
                                text:
                                    '${ExamRules.totalQuestions} soal pilihan ganda',
                              ),
                              _RuleRow(
                                icon: Icons.timer_rounded,
                                text:
                                    'Waktu pengerjaan ${ExamRules.durationMinutes} menit',
                              ),
                              const _RuleRow(
                                icon: Icons.info_outline_rounded,
                                text: 'Soal kosong dihitung salah',
                              ),
                              _RuleRow(
                                icon: Icons.flag_rounded,
                                text:
                                    'Lulus dengan minimal ${ExamRules.minCorrectToPass(ExamRules.totalQuestions)} jawaban benar',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.cardGap),
                        NeuCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Kesiapan Bank Soal',
                                style: textTheme.titleMedium,
                              ),
                              const SizedBox(height: 16),
                              for (final category in QuestionCategory.values)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 14),
                                  child: _ReadinessRow(
                                    category: category,
                                    count: readiness.countFor(category),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (loaded && !readiness.canStart) ...<Widget>[
                          const SizedBox(height: AppSpacing.cardGap),
                          _WarningCard(
                            readiness: readiness,
                            onAddQuestion: _addQuestion,
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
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
            label: 'Mulai Ujian',
            icon: Icons.play_arrow_rounded,
            variant: NeuButtonVariant.primary,
            expand: true,
            loading: _starting,
            onPressed: canStart && !_starting
                ? () => _startExam(provider)
                : null,
          ),
        ),
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 20, color: palette.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _ReadinessRow extends StatelessWidget {
  const _ReadinessRow({required this.category, required this.count});

  final QuestionCategory category;
  final int count;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final color = palette.categoryColor(category);
    final ready = count >= ExamRules.questionsPerCategory;
    final fraction = (count / ExamRules.questionsPerCategory).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(categoryIcon(category), size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(category.label, style: textTheme.bodyMedium)),
            Text(
              '$count/${ExamRules.questionsPerCategory}',
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              ready ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
              size: 18,
              color: ready ? palette.success : palette.warning,
            ),
          ],
        ),
        const SizedBox(height: 8),
        NeuInset(
          height: 8,
          radius: 4,
          depth: NeuDepth.insetSm,
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _WarningCard extends StatelessWidget {
  const _WarningCard({required this.readiness, required this.onAddQuestion});

  final ReadinessResult readiness;
  final ValueChanged<QuestionCategory> onAddQuestion;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final firstShortage = readiness.shortages.keys.first;

    return NeuCard(
      color: palette.warningSoft,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.warning_amber_rounded,
                color: palette.warning,
                size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Simulasi tidak bisa dimulai. ${readiness.shortageMessage}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          NeuButton(
            label: 'Tambah Soal ${firstShortage.label}',
            icon: Icons.add_rounded,
            variant: NeuButtonVariant.secondary,
            onPressed: () => onAddQuestion(firstShortage),
          ),
        ],
      ),
    );
  }
}
