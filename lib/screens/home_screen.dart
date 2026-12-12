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
import '../theme/neu_shadows.dart';
import '../widgets/category_chip.dart';
import '../widgets/neu/neu_button.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_chip.dart';
import '../widgets/neu/neu_icon_badge.dart';
import '../widgets/neu/neu_icon_button.dart';
import '../widgets/neu/neu_progress_ring.dart';
import '../widgets/neu/neu_status_badge.dart';
import '../widgets/state_views.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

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
    Navigator.of(context)
        .pushNamed(AppRoutes.questionBank, arguments: category);
  }

  void _openHistoryResult(ExamResult result) {
    Navigator.of(context).pushNamed(
      AppRoutes.examResult,
      arguments: ResultScreenArgs(result: result, fromHistory: true),
    );
  }

  Future<void> _showSettings() {
    final themeProvider = context.read<ThemeProvider>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Consumer<ThemeProvider>(
          builder: (context, provider, _) {
            final palette = context.palette;
            final textTheme = Theme.of(context).textTheme;

            return SafeArea(
              top: false,
              child: Container(
                decoration: BoxDecoration(
                  color: palette.background,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.xl),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                          child: Text(
                            'Pengaturan',
                            style: textTheme.titleLarge,
                          ),
                        ),
                        NeuIconButton(
                          icon: Icons.close_rounded,
                          tooltip: 'Tutup pengaturan',
                          onPressed: () => Navigator.of(sheetContext).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Tema tampilan',
                      style: textTheme.labelMedium?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: <Widget>[
                        for (final option in <ThemeMode, String>{
                          ThemeMode.system: 'Sistem',
                          ThemeMode.light: 'Terang',
                          ThemeMode.dark: 'Gelap',
                        }.entries)
                          NeuChip(
                            label: option.value,
                            selected: provider.mode == option.key,
                            onTap: () => themeProvider.setMode(option.key),
                          ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    NeuCard(
                      depth: NeuDepth.sm,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('SimTeori 1.0.0', style: textTheme.titleMedium),
                          const SizedBox(height: 6),
                          Text(
                            'Aplikasi latihan ujian teori SIM yang bekerja '
                            'offline. Tidak mengumpulkan data pribadi.',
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final questionProvider = context.watch<QuestionProvider>();
    final historyProvider = context.watch<HistoryProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final palette = context.palette;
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
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: palette.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'SimTeori',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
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
              Text(
                'Kategori soal',
                style: Theme.of(context).textTheme.titleMedium,
              ),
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
              const SizedBox(height: AppSpacing.cardGap),
              _LastScoreSection(
                historyProvider: historyProvider,
                onStart: _openExamIntro,
                onOpenResult: _openHistoryResult,
              ),
              const SizedBox(height: AppSpacing.cardGap),
              Text('Menu', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = (constraints.maxWidth - 16) / 2;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: <Widget>[
                      SizedBox(
                        width: width,
                        child: _MenuCard(
                          icon: Icons.quiz_rounded,
                          label: 'Bank Soal',
                          onTap: _openBank,
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _MenuCard(
                          icon: Icons.history_rounded,
                          label: 'Riwayat',
                          onTap: () =>
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.history),
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _MenuCard(
                          icon: Icons.school_rounded,
                          label: 'Latihan per Kategori',
                          subtitle: 'Bonus',
                          onTap: () =>
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.practice),
                        ),
                      ),
                      SizedBox(
                        width: width,
                        child: _MenuCard(
                          icon: Icons.settings_rounded,
                          label: 'Pengaturan',
                          onTap: _showSettings,
                        ),
                      ),
                    ],
                  );
                },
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
    final showWarning = loaded && !readiness.canStart;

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
                size: 48,
                iconSize: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Simulasi Ujian', style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      'Latihan teori SIM',
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${ExamRules.totalQuestions} soal · ${ExamRules.durationMinutes} '
            'menit · lulus ≥ ${ExamRules.minCorrectToPass(ExamRules.totalQuestions)} benar',
            style: textTheme.bodySmall?.copyWith(
              color: palette.textSecondary,
              fontSize: 13,
            ),
          ),
          if (showWarning) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.warning_amber_rounded,
                  size: 18,
                  color: palette.warning,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Soal belum cukup: $shortageLabel',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.warning,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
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
            size: 40,
            iconSize: 20,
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

    if (historyProvider.state == LoadState.loading &&
        historyProvider.results.isEmpty) {
      return NeuCard(
        child: Row(
          children: <Widget>[
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: palette.surfaceDeep,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Skor terakhir', style: textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Container(
                    width: 120,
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
        child: Row(
          children: <Widget>[
            NeuIconBadge(
              icon: Icons.refresh_rounded,
              color: palette.danger,
              size: 40,
              iconSize: 20,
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
              size: 44,
              iconSize: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Skor terakhir', style: textTheme.titleMedium),
                  const SizedBox(height: 2),
                  Text(
                    'Belum ada percobaan',
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              'Mulai sekarang',
              style: textTheme.labelMedium?.copyWith(color: palette.accent),
            ),
          ],
        ),
      );
    }

    return NeuCard(
      onTap: () => onOpenResult(latest),
      semanticLabel:
          'Skor terakhir ${latest.scorePercent.toStringAsFixed(0)} persen',
      child: Row(
        children: <Widget>[
          NeuProgressRing(
            percent: latest.scorePercent,
            size: 56,
            semanticsLabel:
                'Skor terakhir ${latest.scorePercent.toStringAsFixed(2)} persen',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Skor terakhir', style: textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  formatDateShort(latest.finishedAt),
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          NeuStatusBadge(
            status: latest.passed
                ? NeuStatusKind.lulus
                : NeuStatusKind.tidakLulus,
            compact: true,
          ),
        ],
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.icon,
    required this.label,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 76),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            NeuIconBadge(icon: icon, size: 36, iconSize: 20),
            const SizedBox(height: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: textTheme.titleMedium?.copyWith(fontSize: 15),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textMuted,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
