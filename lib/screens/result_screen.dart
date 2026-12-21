import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../logic/exam_rules.dart';
import '../logic/formatters.dart';
import '../logic/score_calculator.dart';
import '../models/answer_record.dart';
import '../models/exam_result.dart';
import '../models/question.dart';
import '../models/route_args.dart';
import '../providers/history_provider.dart';
import '../providers/load_state.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/neu_shadows.dart';
import '../widgets/category_chip.dart';
import '../widgets/neu/neu_button.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_inset.dart';
import '../widgets/neu/neu_progress_ring.dart';
import '../widgets/neu/neu_status_badge.dart';
import '../widgets/neu/neu_top_bar.dart';
import '../widgets/state_views.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key, required this.args});

  final ResultScreenArgs args;

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final history = context.read<HistoryProvider>();
      if (widget.args.answers == null && widget.args.result.id != null) {
        history.loadAnswers(widget.args.result.id!);
      } else if (!widget.args.fromHistory) {
        // Segarkan kartu skor di Beranda dan daftar Riwayat setelah ujian.
        history.load();
      }
    });
  }

  void _goHome() {
    context.selectNavigationTab(NavigationProvider.homeTab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _handleBack() {
    if (widget.args.fromHistory) {
      Navigator.of(context).pop();
    } else {
      _goHome();
    }
  }

  List<AnswerRecord>? _currentAnswers(HistoryProvider historyProvider) {
    final direct = widget.args.answers;
    if (direct != null) return direct;
    final resultId = widget.args.result.id;
    if (resultId == null) return null;
    if (historyProvider.answersResultId != resultId) return null;
    return historyProvider.answers;
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.args.result;
    final historyProvider = context.watch<HistoryProvider>();
    final answers = _currentAnswers(historyProvider);
    final needsHistoryAnswers = widget.args.answers == null;
    final answersState = needsHistoryAnswers
        ? historyProvider.answersState
        : LoadState.loaded;
    final needsLoading =
        needsHistoryAnswers &&
        result.id != null &&
        (answersState == LoadState.idle ||
            answersState == LoadState.loading ||
            historyProvider.answersResultId != result.id);

    if (needsLoading) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: <Widget>[
              NeuTopBar(title: 'Hasil Ujian', onBack: _handleBack),
              const Expanded(child: LoadingView(message: 'Memuat hasil…')),
            ],
          ),
        ),
      );
    }

    if (answers == null ||
        (needsHistoryAnswers && answersState == LoadState.error)) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: <Widget>[
              NeuTopBar(title: 'Hasil Ujian', onBack: _handleBack),
              Expanded(
                child: ErrorView(
                  message:
                      historyProvider.answersError ??
                      'Gagal memuat rincian jawaban.',
                  onRetry: () {
                    final id = result.id;
                    if (id != null) historyProvider.loadAnswers(id);
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            NeuTopBar(title: 'Hasil Ujian', onBack: _handleBack),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  8,
                  AppSpacing.screenPadding,
                  AppSpacing.xl,
                ),
                children: <Widget>[
                  _ResultHero(result: result),
                  const SizedBox(height: 24),
                  _StatsRow(result: result),
                  const SizedBox(height: AppSpacing.cardGap),
                  _CategoryBreakdown(answers: answers),
                  const SizedBox(height: AppSpacing.cardGap),
                  _TimeInfo(result: result),
                  const SizedBox(height: AppSpacing.cardGap),
                  NeuButton(
                    label: 'Lihat Pembahasan',
                    icon: Icons.lightbulb_outline_rounded,
                    variant: NeuButtonVariant.primary,
                    expand: true,
                    onPressed: answers.isEmpty
                        ? null
                        : () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.examReview,
                              arguments: ReviewScreenArgs(answers: answers),
                            );
                          },
                  ),
                  const SizedBox(height: 12),
                  NeuButton(
                    label: 'Ulangi Simulasi',
                    icon: Icons.replay_rounded,
                    variant: NeuButtonVariant.secondary,
                    expand: true,
                    onPressed: () {
                      Navigator.of(context)
                          .pushReplacementNamed(AppRoutes.examIntro);
                    },
                  ),
                  const SizedBox(height: 8),
                  NeuButton(
                    label: 'Kembali ke Beranda',
                    variant: NeuButtonVariant.ghost,
                    expand: true,
                    onPressed: _goHome,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultHero extends StatelessWidget {
  const _ResultHero({required this.result});

  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final needed =
        ExamRules.minCorrectToPass(result.totalQuestions) - result.correctCount;

    final message = result.passed
        ? 'Mantap! Kamu siap ujian.'
        : needed > 0
        ? 'Butuh $needed jawaban benar lagi untuk lulus.'
        : 'Terus berlatih agar hasilnya lebih baik.';

    return Column(
      children: <Widget>[
        NeuProgressRing(percent: result.scorePercent, size: 180),
        const SizedBox(height: 14),
        NeuStatusBadge(
          status: result.passed
              ? NeuStatusKind.lulus
              : NeuStatusKind.tidakLulus,
        ),
        if (result.timedOut) ...<Widget>[
          const SizedBox(height: 8),
          const NeuStatusBadge(status: NeuStatusKind.waktuHabis, compact: true),
        ],
        const SizedBox(height: 12),
        Text(
          '${result.correctCount} dari ${result.totalQuestions} jawaban benar',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 6),
        Text(
          message,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: 6),
        Text(
          'Skor ${formatPercent(result.scorePercent)}',
          style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
        ),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.result});

  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    final wrong = result.answeredCount - result.correctCount;
    final unanswered = result.totalQuestions - result.answeredCount;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Expanded(
            child: _StatCard(
              icon: Icons.check_circle_outline_rounded,
              color: context.palette.success,
              value: '${result.correctCount}',
              label: 'Benar',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.cancel_outlined,
              color: context.palette.danger,
              value: '$wrong',
              label: 'Salah',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _StatCard(
              icon: Icons.remove_circle_outline_rounded,
              color: context.palette.textMuted,
              value: '$unanswered',
              label: 'Kosong',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuCard(
      depth: NeuDepth.sm,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 8),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: color,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.answers});

  final List<AnswerRecord> answers;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final breakdown = ScoreCalculator.categoryBreakdownFromRecords(answers);

    return NeuCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Per Kategori', style: textTheme.titleMedium),
          const SizedBox(height: 16),
          for (final category in QuestionCategory.values)
            Padding(
              padding: EdgeInsets.only(
                bottom: category == QuestionCategory.values.last ? 0 : 14,
              ),
              child: _CategoryRow(
                category: category,
                score: breakdown[category]!,
                color: palette.categoryColor(category),
              ),
            ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.score,
    required this.color,
  });

  final QuestionCategory category;
  final CategoryScore score;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final fraction = score.total <= 0
        ? 0.0
        : (score.correct / score.total).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(categoryIcon(category), size: 18, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(category.label, style: textTheme.bodyMedium)),
            Text(
              '${score.correct}/${score.total}',
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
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

class _TimeInfo extends StatelessWidget {
  const _TimeInfo({required this.result});

  final ExamResult result;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuCard(
      depth: NeuDepth.sm,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            result.timedOut ? Icons.timer_off_rounded : Icons.timer_rounded,
            size: 18,
            color: result.timedOut ? palette.warning : palette.textSecondary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Waktu terpakai '
              '${formatMmSs(Duration(seconds: result.durationSeconds))} · '
              '${formatDateTimeShort(result.finishedAt)}'
              '${result.timedOut ? '\nSelesai otomatis (waktu habis).' : ''}',
              style: textTheme.bodySmall?.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
