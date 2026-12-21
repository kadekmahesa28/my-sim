import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../logic/exam_rules.dart';
import '../logic/formatters.dart';
import '../models/exam_result.dart';
import '../models/question.dart';
import '../models/route_args.dart';
import '../providers/history_provider.dart';
import '../providers/load_state.dart';
import '../providers/question_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_theme.dart';
import '../theme/neu_shadows.dart';
import '../widgets/category_chip.dart';
import '../widgets/neu/neu_button.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_icon_badge.dart';
import '../widgets/neu/neu_icon_button.dart';
import '../widgets/neu/neu_inset.dart';
import '../widgets/neu/neu_pressable.dart';
import '../widgets/neu/neu_progress_ring.dart';
import '../widgets/neu/neu_status_badge.dart';
import '../widgets/neu/neu_surface.dart';
import '../widgets/state_views.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.onOpenBank,
    this.onOpenPractice,
    this.onOpenHistory,
  });

  final ValueChanged<QuestionCategory?>? onOpenBank;
  final VoidCallback? onOpenPractice;
  final VoidCallback? onOpenHistory;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final questionProvider = context.read<QuestionProvider>();
      if (questionProvider.state == LoadState.idle) {
        questionProvider.load();
      }
      final historyProvider = context.read<HistoryProvider>();
      if (historyProvider.state == LoadState.idle) {
        historyProvider.load();
      }
    });
  }

  void _openExamIntro() {
    Navigator.of(context).pushNamed(AppRoutes.examIntro);
  }

  void _openBank([QuestionCategory? category]) {
    final callback = widget.onOpenBank;
    if (callback != null) {
      callback(category);
      return;
    }
    Navigator.of(context)
        .pushNamed(AppRoutes.questionBank, arguments: category);
  }

  void _openAddQuestion() {
    Navigator.of(context)
        .pushNamed(AppRoutes.questionForm, arguments: const QuestionFormArgs());
  }

  void _openPractice() {
    final callback = widget.onOpenPractice;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.practice);
  }

  void _openHistory() {
    final callback = widget.onOpenHistory;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).pushNamed(AppRoutes.history);
  }

  void _openHistoryResult(ExamResult result) {
    Navigator.of(context).pushNamed(
      AppRoutes.examResult,
      arguments: ResultScreenArgs(result: result, fromHistory: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final questionProvider = context.watch<QuestionProvider>();
    final historyProvider = context.watch<HistoryProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenPadding,
            8,
            AppSpacing.screenPadding,
            AppSpacing.xl,
          ),
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Siap latihan hari ini?',
                        style: textTheme.bodyMedium?.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text('SimTeori', style: textTheme.headlineMedium),
                    ],
                  ),
                ),
                NeuIconButton(
                  icon: isDark
                      ? Icons.light_mode_rounded
                      : Icons.dark_mode_rounded,
                  tooltip: isDark
                      ? 'Gunakan tema terang'
                      : 'Gunakan tema gelap',
                  onPressed: () =>
                      themeProvider.toggle(Theme.of(context).brightness),
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (questionProvider.state == LoadState.error)
              SizedBox(
                height: 420,
                child: ErrorView(
                  message:
                      questionProvider.errorMessage ??
                      'Gagal memuat bank soal.',
                  onRetry: () {
                    questionProvider.load();
                    historyProvider.load();
                  },
                ),
              )
            else ...<Widget>[
              _HeroSection(
                questionProvider: questionProvider,
                onStart: _openExamIntro,
              ),
              const SizedBox(height: AppSpacing.cardGap),
              Text('Kategori soal', style: textTheme.titleMedium),
              const SizedBox(height: 12),
              if (questionProvider.state == LoadState.loading &&
                  questionProvider.questions.isEmpty)
                const LoadingView(skeleton: true)
              else
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      for (final category
                          in QuestionCategory.values) ...<Widget>[
                        Expanded(
                          child: _CategoryCard(
                            category: category,
                            count: questionProvider.countFor(category),
                            onTap: () => _openBank(category),
                          ),
                        ),
                        if (category != QuestionCategory.values.last)
                          const SizedBox(width: 12),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              _AddQuestionShortcut(onTap: _openAddQuestion),
              const SizedBox(height: AppSpacing.cardGap),
              _PracticeBanner(onTap: _openPractice),
              const SizedBox(height: AppSpacing.cardGap),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text('Perkembangan', style: textTheme.titleMedium),
                  ),
                  _SectionAction(
                    label: 'Lihat riwayat',
                    semanticLabel: 'Lihat riwayat skor',
                    onTap: _openHistory,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              _LastScoreSection(
                historyProvider: historyProvider,
                onStart: _openExamIntro,
                onOpenResult: _openHistoryResult,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.questionProvider, required this.onStart});

  final QuestionProvider questionProvider;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final readiness = questionProvider.readiness;
    final loaded = questionProvider.state == LoadState.loaded;
    final loading =
        (questionProvider.state == LoadState.loading ||
            questionProvider.state == LoadState.idle) &&
        questionProvider.questions.isEmpty;
    final showWarning = loaded && !readiness.canStart;
    final total = ExamRules.totalQuestions;
    final minCorrect = ExamRules.minCorrectToPass(total);

    final shortageLabel = readiness.shortages.entries
        .map((entry) => '${entry.key.label} kurang ${entry.value}')
        .join(' · ');

    return NeuCard(
      depth: NeuDepth.lg,
      radius: AppRadius.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const NeuIconBadge(
                icon: Icons.assignment_rounded,
                size: 52,
                iconSize: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Simulasi Ujian', style: textTheme.titleLarge),
                    const SizedBox(height: 2),
                    Text(
                      'Ujian teori SIM dengan timer',
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: _HeroStat(
                  icon: Icons.quiz_rounded,
                  value: '$total',
                  label: 'Soal',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HeroStat(
                  icon: Icons.timer_rounded,
                  value: '${ExamRules.durationMinutes}',
                  label: 'Menit',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _HeroStat(
                  icon: Icons.verified_rounded,
                  value: '≥ $minCorrect',
                  label: 'Benar',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (loading)
            _HeroNote(
              icon: Icons.hourglass_top_rounded,
              color: palette.textSecondary,
              text: 'Menyiapkan bank soal…',
            )
          else if (showWarning)
            _HeroNote(
              icon: Icons.warning_amber_rounded,
              color: palette.warning,
              text: 'Soal belum cukup: $shortageLabel',
              emphasize: true,
            )
          else if (loaded)
            _HeroNote(
              icon: Icons.check_circle_rounded,
              color: palette.success,
              text:
                  'Bank soal siap · ${questionProvider.totalCount} soal '
                  'tersedia',
            ),
          const SizedBox(height: 16),
          NeuButton(
            label: 'Mulai Simulasi',
            icon: Icons.play_arrow_rounded,
            variant: NeuButtonVariant.primary,
            expand: true,
            onPressed: loaded ? onStart : null,
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuSurface(
      depth: NeuDepth.sm,
      radius: AppRadius.md,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Column(
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 15, color: palette.accent),
              const SizedBox(width: 5),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: kTabularFigures,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            style: textTheme.bodySmall?.copyWith(
              color: palette.textSecondary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroNote extends StatelessWidget {
  const _HeroNote({
    required this.icon,
    required this.color,
    required this.text,
    this.emphasize = false,
  });

  final IconData icon;
  final Color color;
  final String text;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 17, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodySmall?.copyWith(
              color: emphasize ? color : palette.textSecondary,
              fontWeight: emphasize ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.count,
    required this.onTap,
  });

  final QuestionCategory category;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final color = palette.categoryColor(category);
    final ready = count >= ExamRules.questionsPerCategory;
    final shortage = ExamRules.questionsPerCategory - count;

    return NeuCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
      onTap: onTap,
      semanticLabel: 'Kategori ${category.label}, $count soal',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          NeuIconBadge(
            icon: categoryIcon(category),
            color: color,
            size: 42,
            iconSize: 21,
          ),
          const SizedBox(height: 8),
          Text(
            category.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleMedium?.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 4),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: <Widget>[
              Text(
                '$count soal',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              if (ready)
                Icon(
                  Icons.check_circle_rounded,
                  size: 14,
                  color: palette.success,
                )
              else
                Text(
                  'kurang $shortage',
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddQuestionShortcut extends StatelessWidget {
  const _AddQuestionShortcut({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuCard(
      accentStripe: palette.accent,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      onTap: onTap,
      semanticLabel: 'Tambah soal baru ke bank soal',
      child: Row(
        children: <Widget>[
          const NeuIconBadge(
            icon: Icons.post_add_rounded,
            size: 42,
            iconSize: 21,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Tambah Soal',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  'Buat soal baru untuk bank soal',
                  maxLines: 2,
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          NeuSurface(
            depth: NeuDepth.insetSm,
            radius: AppRadius.pill,
            color: palette.surfaceDeep,
            width: 34,
            height: 34,
            child: Center(
              child: Icon(Icons.add_rounded, size: 19, color: palette.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeBanner extends StatelessWidget {
  const _PracticeBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      semanticLabel: 'Latihan per Kategori, tanpa timer, pembahasan langsung',
      child: Row(
        children: <Widget>[
          const NeuIconBadge(
            icon: Icons.school_rounded,
            size: 44,
            iconSize: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Latihan per Kategori',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 2),
                Text(
                  'Bonus · tanpa timer dan pembahasan langsung',
                  maxLines: 2,
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
        ],
      ),
    );
  }
}

class _SectionAction extends StatelessWidget {
  const _SectionAction({
    required this.label,
    required this.onTap,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      onTap: onTap,
      excludeSemantics: true,
      child: NeuPressable(
        onTap: onTap,
        builder: (context, pressed) {
          return Opacity(
            opacity: pressed ? 0.55 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    style: textTheme.labelMedium?.copyWith(
                      color: palette.accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: palette.accent,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _LastScoreSection extends StatelessWidget {
  const _LastScoreSection({
    required this.historyProvider,
    required this.onStart,
    required this.onOpenResult,
  });

  final HistoryProvider historyProvider;
  final VoidCallback onStart;
  final ValueChanged<ExamResult> onOpenResult;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final loading =
        (historyProvider.state == LoadState.loading ||
            historyProvider.state == LoadState.idle) &&
        historyProvider.results.isEmpty;
    if (loading) {
      return NeuCard(
        child: Row(
          children: <Widget>[
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: palette.surfaceDeep,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Skor terakhir', style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Container(
                    width: 150,
                    height: 12,
                    decoration: BoxDecoration(
                      color: palette.surfaceDeep,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 100,
                    height: 12,
                    decoration: BoxDecoration(
                      color: palette.surfaceDeep,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    if (historyProvider.state == LoadState.error) {
      return NeuCard(
        onTap: historyProvider.load,
        semanticLabel: 'Gagal memuat riwayat skor, coba lagi',
        child: Row(
          children: <Widget>[
            NeuIconBadge(
              icon: Icons.refresh_rounded,
              color: palette.danger,
              size: 42,
              iconSize: 21,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                historyProvider.errorMessage ?? 'Gagal memuat riwayat skor.',
                style: textTheme.bodyMedium,
              ),
            ),
            Text(
              'Coba lagi',
              style: textTheme.labelMedium?.copyWith(color: palette.accent),
            ),
          ],
        ),
      );
    }

    final latest = historyProvider.latest;
    if (latest == null) {
      return NeuCard(
        onTap: onStart,
        semanticLabel: 'Belum ada percobaan, mulai simulasi',
        child: Row(
          children: <Widget>[
            const NeuIconBadge(
              icon: Icons.insights_rounded,
              size: 46,
              iconSize: 23,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Skor terakhir', style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Belum ada percobaan. Mulai simulasi pertamamu.',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: palette.textSecondary),
          ],
        ),
      );
    }

    final percentText = formatPercent(latest.scorePercent);
    return NeuCard(
      onTap: () => onOpenResult(latest),
      semanticLabel:
          'Skor terakhir $percentText, ${latest.correctCount} dari '
          '${latest.totalQuestions} benar, '
          '${latest.passed ? 'lulus' : 'tidak lulus'}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              NeuProgressRing(
                percent: latest.scorePercent,
                size: 64,
                semanticsLabel: 'Skor terakhir $percentText',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Skor terakhir', style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${latest.correctCount}/${latest.totalQuestions} benar · '
                      '${formatDateShort(latest.finishedAt)}',
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    NeuStatusBadge(
                      status: latest.passed
                          ? NeuStatusKind.lulus
                          : NeuStatusKind.tidakLulus,
                      compact: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          NeuInset(
            radius: AppRadius.md,
            depth: NeuDepth.insetSm,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _MiniStat(
                    value: '${historyProvider.attempts}',
                    label: 'Percobaan',
                  ),
                ),
                Expanded(
                  child: _MiniStat(
                    value: formatPercent(historyProvider.bestScore),
                    label: 'Terbaik',
                  ),
                ),
                Expanded(
                  child: _MiniStat(
                    value: formatPercent(historyProvider.averageScore),
                    label: 'Rata-rata',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: <Widget>[
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: kTabularFigures,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          style: textTheme.bodySmall?.copyWith(
            color: palette.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}
