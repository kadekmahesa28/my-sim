import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/question.dart';
import '../providers/load_state.dart';
import '../providers/practice_provider.dart';
import '../providers/question_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/neu_shadows.dart';
import '../widgets/category_chip.dart';
import '../widgets/neu/neu_button.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_chip.dart';
import '../widgets/neu/neu_dialog.dart';
import '../widgets/neu/neu_inset.dart';
import '../widgets/neu/neu_option_tile.dart';
import '../widgets/neu/neu_progress_ring.dart';
import '../widgets/neu/neu_snackbar.dart';
import '../widgets/neu/neu_top_bar.dart';
import '../widgets/state_views.dart';

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<PracticeScreen> createState() => PracticeScreenState();
}

class PracticeScreenState extends State<PracticeScreen> {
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

  void _startPractice(QuestionProvider questions, QuestionCategory category) {
    final practice = context.read<PracticeProvider>();
    practice.start(category, questions.questions);
    if (practice.total == 0) {
      showNeuSnackBar(
        context,
        'Belum ada soal pada kategori ${category.label}.',
        kind: NeuSnackKind.warning,
      );
      practice.reset();
    }
  }

  Future<void> handleBack() async {
    final practice = context.read<PracticeProvider>();
    if (practice.finished ||
        (practice.currentIndex == 0 && !practice.isAnswered)) {
      practice.reset();
      return;
    }

    final confirmed = await showNeuConfirmDialog(
      context,
      title: 'Keluar dari latihan?',
      message: 'Progres latihan pada sesi ini akan hilang.',
      confirmLabel: 'Keluar',
      icon: Icons.logout_rounded,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    practice.reset();
  }

  @override
  Widget build(BuildContext context) {
    final questions = context.watch<QuestionProvider>();
    final practice = context.watch<PracticeProvider>();

    if (practice.category == null) {
      return _buildChooser(context, questions);
    }
    if (practice.finished) {
      return _buildFinished(context, practice);
    }
    return _buildPractice(context, practice);
  }

  Widget _buildChooser(BuildContext context, QuestionProvider questions) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            NeuTopBar(
              title: 'Latihan per Kategori',
              showBack: !widget.embedded,
            ),
            Expanded(
              child:
                  questions.state == LoadState.loading &&
                      questions.questions.isEmpty
                  ? const LoadingView()
                  : questions.state == LoadState.error &&
                        questions.questions.isEmpty
                  ? ErrorView(
                      message:
                          questions.errorMessage ?? 'Gagal memuat bank soal.',
                      onRetry: questions.load,
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        8,
                        AppSpacing.screenPadding,
                        AppSpacing.xl,
                      ),
                      children: <Widget>[
                        Text(
                          'Pilih kategori',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Latihan tanpa timer. Lihat pembahasan setelah '
                          'setiap jawaban.',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: context.palette.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.cardGap),
                        for (final category
                            in QuestionCategory.values) ...<Widget>[
                          _CategoryPracticeCard(
                            category: category,
                            count: questions.countFor(category),
                            onTap: questions.countFor(category) > 0
                                ? () => _startPractice(questions, category)
                                : null,
                          ),
                          const SizedBox(height: 16),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPractice(BuildContext context, PracticeProvider practice) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final question = practice.currentQuestion;
    final category = practice.category;
    if (question == null || category == null) {
      return const Scaffold(body: SafeArea(child: LoadingView()));
    }

    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isLast = practice.currentIndex >= practice.total - 1;
    final progress = practice.total <= 0
        ? 0.0
        : (practice.currentIndex + 1) / practice.total;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            NeuTopBar(title: 'Latihan · ${category.label}', onBack: handleBack),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        '${practice.currentIndex + 1} / ${practice.total}',
                        style: textTheme.titleMedium?.copyWith(
                          fontFeatures: const <FontFeature>[
                            FontFeature.tabularFigures(),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const NeuStaticPill(
                        label: 'Tanpa timer',
                        icon: Icons.timer_off_rounded,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  NeuInset(
                    height: 6,
                    radius: 3,
                    depth: NeuDepth.insetSm,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: FractionallySizedBox(
                        widthFactor: progress,
                        heightFactor: 1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: palette.accent,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  18,
                  AppSpacing.screenPadding,
                  24,
                ),
                children: <Widget>[
                  NeuCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CategoryChip(category: question.category),
                        const SizedBox(height: 12),
                        Text(question.text, style: textTheme.bodyLarge),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  for (var index = 0; index < 4; index++) ...<Widget>[
                    _buildOption(context, practice, question, index),
                    if (index < 3) const SizedBox(height: 14),
                  ],
                  AnimatedSize(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: practice.isAnswered
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: _ExplanationBox(
                              explanation: question.explanation,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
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
            label: isLast ? 'Selesai' : 'Lanjut',
            icon: isLast ? Icons.flag_rounded : Icons.arrow_forward_rounded,
            variant: NeuButtonVariant.primary,
            expand: true,
            onPressed: practice.isAnswered ? practice.next : null,
          ),
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context,
    PracticeProvider practice,
    Question question,
    int index,
  ) {
    final answered = practice.isAnswered;
    final isCorrect = index == question.correctIndex;
    final isSelected = index == practice.selectedIndex;

    if (!answered) {
      return NeuOptionTile(
        label: String.fromCharCode(65 + index),
        text: question.options[index],
        onTap: () => practice.select(index),
      );
    }

    if (isCorrect) {
      return NeuOptionTile(
        label: String.fromCharCode(65 + index),
        text: question.options[index],
        state: NeuOptionState.correct,
        caption: isSelected ? 'Benar' : 'Kunci',
      );
    }

    if (isSelected) {
      return NeuOptionTile(
        label: String.fromCharCode(65 + index),
        text: question.options[index],
        state: NeuOptionState.wrong,
        caption: 'Jawabanmu · Salah',
      );
    }

    return NeuOptionTile(
      label: String.fromCharCode(65 + index),
      text: question.options[index],
      state: NeuOptionState.inactive,
    );
  }

  Widget _buildFinished(BuildContext context, PracticeProvider practice) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final category = practice.category;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            NeuTopBar(title: 'Hasil Latihan', onBack: practice.reset),
            Expanded(
              child: ListView(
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
                        if (category != null)
                          CategoryChip(category: category, withIcon: true),
                        const SizedBox(height: 18),
                        NeuProgressRing(
                          percent: practice.percent,
                          size: 150,
                          semanticsLabel:
                              'Latihan selesai, skor ${practice.percent}',
                        ),
                        const SizedBox(height: 18),
                        Text('Latihan selesai', style: textTheme.titleLarge),
                        const SizedBox(height: 6),
                        Text(
                          '${practice.correctCount} dari ${practice.total} benar',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          practice.percent >= 70
                              ? 'Bagus! Pertahankan pemahamanmu tentang '
                                    '${category?.label ?? 'materi ini'}.'
                              : 'Tinjau kembali pembahasan tadi sebelum '
                                    'mencoba lagi.',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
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
            12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              NeuButton(
                label: 'Ulangi',
                icon: Icons.replay_rounded,
                variant: NeuButtonVariant.primary,
                expand: true,
                onPressed: practice.restart,
              ),
              const SizedBox(height: 10),
              NeuButton(
                label: 'Pilih Kategori Lain',
                variant: NeuButtonVariant.secondary,
                expand: true,
                onPressed: practice.reset,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryPracticeCard extends StatelessWidget {
  const _CategoryPracticeCard({
    required this.category,
    required this.count,
    required this.onTap,
  });

  final QuestionCategory category;
  final int count;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final enabled = count > 0;

    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: NeuCard(
        depth: enabled ? NeuDepth.md : NeuDepth.flat,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        semanticLabel: enabled
            ? 'Latihan kategori ${category.label}, $count soal'
            : 'Kategori ${category.label} belum ada soal',
        child: Row(
          children: <Widget>[
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: palette.surface,
                shape: BoxShape.circle,
                boxShadow: enabled ? raised(palette, NeuDepth.sm) : null,
              ),
              child: Icon(
                categoryIcon(category),
                size: 24,
                color: palette.categoryColor(category),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(category.label, style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    enabled ? '$count soal' : 'Belum ada soal',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (enabled)
              Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _ExplanationBox extends StatelessWidget {
  const _ExplanationBox({required this.explanation});

  final String explanation;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuInset(
      radius: AppRadius.md,
      depth: NeuDepth.insetSm,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.lightbulb_rounded, size: 18, color: palette.accent),
              const SizedBox(width: 6),
              Text(
                'Pembahasan',
                style: textTheme.labelLarge?.copyWith(color: palette.accent),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            explanation,
            style: textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}
