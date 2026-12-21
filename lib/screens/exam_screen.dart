import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../logic/exam_rules.dart';
import '../models/route_args.dart';
import '../providers/exam_provider.dart';
import '../providers/navigation_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/category_chip.dart';
import '../widgets/neu/neu_button.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_dialog.dart';
import '../widgets/neu/neu_icon_button.dart';
import '../widgets/neu/neu_option_tile.dart';
import '../widgets/neu/neu_question_grid.dart';
import '../widgets/neu/neu_snackbar.dart';
import '../widgets/neu/neu_timer_badge.dart';
import '../widgets/state_views.dart';

class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key});

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final ScrollController _scrollController = ScrollController();

  ExamProvider? _provider;
  bool _navigated = false;
  int _lastIndex = 0;
  bool _announcedFiveMinutes = false;
  bool _announcedOneMinute = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<ExamProvider>();
      _provider = provider;
      provider.addListener(_onExamChanged);
      _onExamChanged();
    });
  }

  @override
  void dispose() {
    _provider?.removeListener(_onExamChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _onExamChanged() {
    final provider = _provider;
    if (provider == null || !mounted) return;

    final seconds = provider.remaining.inSeconds;
    if (!_announcedFiveMinutes && seconds <= 300 && seconds > 60) {
      _announcedFiveMinutes = true;
      SemanticsService.sendAnnouncement(
        View.of(context),
        'Sisa waktu lima menit',
        TextDirection.ltr,
      );
    }
    if (!_announcedOneMinute && seconds <= 60 && seconds > 0) {
      _announcedOneMinute = true;
      SemanticsService.sendAnnouncement(
        View.of(context),
        'Sisa waktu satu menit',
        TextDirection.ltr,
      );
    }

    if (_navigated || !provider.isFinished || provider.lastResult == null) {
      return;
    }

    _navigated = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final result = provider.lastResult;
      if (result == null) return;

      if (result.timedOut) {
        await showNeuInfoDialog(
          context,
          title: 'Waktu habis',
          message: 'Ujian diselesaikan otomatis dan jawaban telah dihitung.',
          buttonLabel: 'Lihat Hasil',
          icon: Icons.timer_off_rounded,
          warning: true,
          barrierDismissible: false,
        );
      }
      if (!mounted) return;

      if (provider.saveError != null) {
        showNeuSnackBar(
          context,
          provider.saveError!,
          kind: NeuSnackKind.danger,
        );
      }

      Navigator.of(context).pushReplacementNamed(
        AppRoutes.examResult,
        arguments: ResultScreenArgs(
          result: result,
          answers: provider.lastAnswers,
        ),
      );
    });
  }

  void _jumpToTopIfNeeded(int currentIndex) {
    if (_lastIndex == currentIndex) return;
    _lastIndex = currentIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });
  }

  Future<void> _confirmFinish() async {
    final provider = context.read<ExamProvider>();
    if (provider.isFinished || provider.isSavingResult) return;

    final unanswered = provider.unansweredCount;
    final confirmed = await showNeuConfirmDialog(
      context,
      title: 'Selesaikan ujian?',
      message: unanswered > 0
          ? 'Masih ada $unanswered soal belum dijawab dan akan dihitung salah.'
          : 'Semua soal sudah dijawab.',
      confirmLabel: 'Selesai',
      icon: Icons.flag_rounded,
    );
    if (!confirmed || !mounted) return;
    await provider.finish();
  }

  Future<void> _confirmExit() async {
    final provider = context.read<ExamProvider>();
    if (provider.isFinished) return;

    final confirmed = await showNeuConfirmDialog(
      context,
      title: 'Keluar dari ujian?',
      message:
          'Jawaban tidak akan disimpan dan ujian dibatalkan. Yakin ingin '
          'keluar?',
      confirmLabel: 'Keluar',
      icon: Icons.logout_rounded,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    provider.cancel();
    context.selectNavigationTab(NavigationProvider.homeTab);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  void _openGrid(ExamProvider provider) {
    NeuQuestionGrid.show(
      context,
      total: provider.totalQuestions,
      answeredIndexes: provider.answeredIndexes,
      currentIndex: provider.currentIndex,
      onSelect: provider.goTo,
      onFinish: _confirmFinish,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamProvider>();
    final palette = context.palette;

    if (provider.questions.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: EmptyView(
            icon: Icons.assignment_late_outlined,
            title: 'Ujian belum dimulai',
            message: 'Buka Persiapan Ujian untuk memulai simulasi baru.',
            actionLabel: 'Ke Persiapan Ujian',
            onAction: () {
              Navigator.of(context).pushReplacementNamed(AppRoutes.examIntro);
            },
          ),
        ),
      );
    }

    if (provider.isFinished) {
      return Scaffold(
        body: SafeArea(
          child: LoadingView(
            message: provider.isSavingResult
                ? 'Menyimpan hasil…'
                : 'Menyiapkan hasil…',
          ),
        ),
      );
    }

    final question = provider.currentQuestion;
    if (question == null) {
      return const Scaffold(body: SafeArea(child: LoadingView()));
    }

    _jumpToTopIfNeeded(provider.currentIndex);
    final isLastQuestion = provider.currentIndex >= provider.totalQuestions - 1;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmExit();
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  8,
                  AppSpacing.screenPadding,
                  0,
                ),
                child: Row(
                  children: <Widget>[
                    NeuIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Keluar dari ujian',
                      onPressed: _confirmExit,
                    ),
                    Expanded(
                      child: Text(
                        'Soal ${provider.currentIndex + 1} / '
                        '${provider.totalQuestions}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
                    NeuTimerBadge(remaining: provider.remaining),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  12,
                  AppSpacing.screenPadding,
                  0,
                ),
                child: NeuTimeProgressBar(
                  remaining: provider.remaining,
                  total: ExamRules.duration,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    18,
                    AppSpacing.screenPadding,
                    24,
                  ),
                  child: AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) {
                      final offset = Tween<Offset>(
                        begin: const Offset(0.06, 0),
                        end: Offset.zero,
                      ).animate(animation);
                      return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(position: offset, child: child),
                      );
                    },
                    child: Column(
                      key: ValueKey<int>(provider.currentIndex),
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        NeuCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              CategoryChip(category: question.category),
                              const SizedBox(height: 12),
                              Text(
                                question.text,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        for (var index = 0; index < 4; index++) ...<Widget>[
                          NeuOptionTile(
                            label: String.fromCharCode(65 + index),
                            text: question.options[index],
                            state: provider.currentAnswer == index
                                ? NeuOptionState.selected
                                : NeuOptionState.normal,
                            onTap: () {
                              context.read<ExamProvider>().selectAnswer(index);
                            },
                          ),
                          if (index < 3) const SizedBox(height: 14),
                        ],
                      ],
                    ),
                  ),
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
            child: Row(
              children: <Widget>[
                NeuIconButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Soal sebelumnya',
                  onPressed: provider.currentIndex > 0 ? provider.prev : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NeuButton(
                    label: 'Daftar Soal',
                    subtitle:
                        '${provider.answeredCount}/${provider.totalQuestions} terjawab',
                    icon: Icons.grid_view_rounded,
                    variant: NeuButtonVariant.secondary,
                    expand: true,
                    onPressed: () => _openGrid(provider),
                  ),
                ),
                const SizedBox(width: 12),
                if (isLastQuestion)
                  NeuButton(
                    label: 'Selesai',
                    icon: Icons.flag_rounded,
                    variant: NeuButtonVariant.primary,
                    onPressed: _confirmFinish,
                  )
                else
                  NeuIconButton(
                    icon: Icons.chevron_right_rounded,
                    tooltip: 'Soal berikutnya',
                    onPressed:
                        provider.currentIndex < provider.totalQuestions - 1
                        ? provider.next
                        : null,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
