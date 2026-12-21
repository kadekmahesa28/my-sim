import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../logic/formatters.dart';
import '../models/exam_result.dart';
import '../models/route_args.dart';
import '../providers/history_provider.dart';
import '../providers/load_state.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/neu_shadows.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_dialog.dart';
import '../widgets/neu/neu_icon_button.dart';
import '../widgets/neu/neu_progress_ring.dart';
import '../widgets/neu/neu_snackbar.dart';
import '../widgets/neu/neu_status_badge.dart';
import '../widgets/neu/neu_top_bar.dart';
import '../widgets/state_views.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<HistoryProvider>();
      if (provider.state == LoadState.idle) {
        provider.load();
      }
    });
  }

  void _openResult(ExamResult result) {
    Navigator.of(context).pushNamed(
      AppRoutes.examResult,
      arguments: ResultScreenArgs(result: result, fromHistory: true),
    );
  }

  Future<void> _confirmClearAll() async {
    final provider = context.read<HistoryProvider>();
    final confirmed = await showNeuConfirmDialog(
      context,
      title: 'Hapus semua riwayat?',
      message:
          'Seluruh riwayat skor dan pembahasan akan dihapus permanen. '
          'Tindakan ini tidak dapat dibatalkan.',
      confirmLabel: 'Hapus semua',
      icon: Icons.delete_sweep_rounded,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final success = await provider.clearAll();
    if (!mounted) return;
    showNeuSnackBar(
      context,
      success
          ? 'Semua riwayat dihapus.'
          : provider.errorMessage ?? 'Gagal menghapus riwayat.',
      kind: success ? NeuSnackKind.success : NeuSnackKind.danger,
    );
  }

  Future<void> _confirmDeleteOne(ExamResult result) async {
    final id = result.id;
    if (id == null) return;
    final provider = context.read<HistoryProvider>();

    final confirmed = await showNeuConfirmDialog(
      context,
      title: 'Hapus riwayat ini?',
      message: 'Riwayat skor dan pembahasan sesi ini akan dihapus.',
      confirmLabel: 'Hapus',
      icon: Icons.delete_outline_rounded,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    final success = await provider.delete(id);
    if (!mounted) return;
    showNeuSnackBar(
      context,
      success
          ? 'Riwayat dihapus.'
          : provider.errorMessage ?? 'Gagal menghapus riwayat.',
      kind: success ? NeuSnackKind.success : NeuSnackKind.danger,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HistoryProvider>();
    final palette = context.palette;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            NeuTopBar(
              title: 'Riwayat Skor',
              showBack: !widget.embedded,
              actions: provider.results.isEmpty
                  ? const <Widget>[]
                  : <Widget>[
                      NeuIconButton(
                        icon: Icons.delete_sweep_rounded,
                        tooltip: 'Hapus semua riwayat',
                        color: palette.danger,
                        onPressed: _confirmClearAll,
                      ),
                    ],
            ),
            Expanded(child: _buildBody(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(HistoryProvider provider) {
    if (provider.state == LoadState.loading && provider.results.isEmpty) {
      return const LoadingView(skeleton: true);
    }
    if (provider.state == LoadState.error && provider.results.isEmpty) {
      return ErrorView(
        message: provider.errorMessage ?? 'Gagal memuat riwayat skor.',
        onRetry: provider.load,
      );
    }
    if (provider.results.isEmpty) {
      return EmptyView(
        icon: Icons.history_rounded,
        title: 'Belum ada riwayat',
        message: 'Coba simulasi pertamamu sekarang dan lihat skormu di sini.',
        actionLabel: 'Mulai Simulasi',
        actionIcon: Icons.play_arrow_rounded,
        onAction: () {
          Navigator.of(context).pushNamed(AppRoutes.examIntro);
        },
      );
    }

    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      color: palette.accent,
      backgroundColor: palette.background,
      onRefresh: provider.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          8,
          AppSpacing.screenPadding,
          AppSpacing.xl,
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        children: <Widget>[
          Text('Ringkasan', style: textTheme.titleMedium),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: <Widget>[
                  SizedBox(
                    width: width,
                    child: _SummaryCard(
                      value: '${provider.attempts}',
                      label: 'Percobaan',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _SummaryCard(
                      value: formatPercent(provider.bestScore),
                      label: 'Skor terbaik',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _SummaryCard(
                      value: formatPercent(provider.averageScore),
                      label: 'Rata-rata',
                    ),
                  ),
                  SizedBox(
                    width: width,
                    child: _SummaryCard(
                      value: '${provider.passedCount}',
                      label: 'Jumlah lulus',
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.cardGap),
          Text('Percobaan terbaru', style: textTheme.titleMedium),
          const SizedBox(height: 12),
          for (final result in provider.results) ...<Widget>[
            _HistoryTile(
              result: result,
              onTap: () => _openResult(result),
              onDelete: () => _confirmDeleteOne(result),
            ),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuCard(
      depth: NeuDepth.sm,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: textTheme.titleLarge?.copyWith(
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.result,
    required this.onTap,
    required this.onDelete,
  });

  final ExamResult result;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final id = result.id;

    final card = NeuCard(
      onTap: onTap,
      onLongPress: onDelete,
      semanticLabel:
          'Riwayat ${formatDateShort(result.finishedAt)}, skor '
          '${formatPercent(result.scorePercent)}',
      child: Row(
        children: <Widget>[
          NeuProgressRing(
            percent: result.scorePercent,
            size: 48,
            semanticsLabel: 'Skor ${formatPercent(result.scorePercent)}',
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  formatDateShort(result.finishedAt),
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  '${result.correctCount}/${result.totalQuestions} benar · '
                  '${formatMmSs(Duration(seconds: result.durationSeconds))}',
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              NeuStatusBadge(
                status: result.passed
                    ? NeuStatusKind.lulus
                    : NeuStatusKind.tidakLulus,
                compact: true,
              ),
              if (result.timedOut) ...<Widget>[
                const SizedBox(height: 4),
                Icon(Icons.timer_off_rounded, size: 15, color: palette.warning),
              ],
            ],
          ),
        ],
      ),
    );

    if (id == null) return card;

    return Dismissible(
      key: ValueKey<int>(id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return showNeuConfirmDialog(
          context,
          title: 'Hapus riwayat ini?',
          message: 'Riwayat skor dan pembahasan sesi ini akan dihapus.',
          confirmLabel: 'Hapus',
          icon: Icons.delete_outline_rounded,
          destructive: true,
        );
      },
      onDismissed: (_) async {
        final provider = context.read<HistoryProvider>();
        final success = await provider.delete(id);
        if (!context.mounted) return;
        showNeuSnackBar(
          context,
          success
              ? 'Riwayat dihapus.'
              : provider.errorMessage ?? 'Gagal menghapus riwayat.',
          kind: success ? NeuSnackKind.success : NeuSnackKind.danger,
        );
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: palette.dangerSoft,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Icon(Icons.delete_rounded, color: palette.danger, size: 28),
      ),
      child: card,
    );
  }
}
