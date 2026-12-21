import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../logic/formatters.dart';
import '../models/question.dart';
import '../models/route_args.dart';
import '../providers/load_state.dart';
import '../providers/question_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../widgets/category_chip.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_chip.dart';
import '../widgets/neu/neu_dialog.dart';
import '../widgets/neu/neu_fab.dart';
import '../widgets/neu/neu_snackbar.dart';
import '../widgets/neu/neu_text_field.dart';
import '../widgets/neu/neu_top_bar.dart';
import '../widgets/state_views.dart';

class QuestionBankScreen extends StatefulWidget {
  const QuestionBankScreen({
    super.key,
    this.initialCategory,
    this.embedded = false,
  });

  final QuestionCategory? initialCategory;
  final bool embedded;

  @override
  State<QuestionBankScreen> createState() => QuestionBankScreenState();
}

class QuestionBankScreenState extends State<QuestionBankScreen> {
  late final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<QuestionProvider>();
      if (provider.state == LoadState.idle) {
        provider.load();
      }
      selectCategory(widget.initialCategory);
    });
  }

  void selectCategory(QuestionCategory? category) {
    final provider = context.read<QuestionProvider>();
    provider.setFilter(category);
    provider.setQuery('');
    _searchController.clear();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(Question question) async {
    final id = question.id;
    if (id == null) return;
    final provider = context.read<QuestionProvider>();

    final confirmed = await showNeuConfirmDialog(
      context,
      title: 'Hapus soal?',
      message:
          'Soal ini akan dihapus dari bank soal. Tindakan ini tidak dapat '
          'dibatalkan.',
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
          ? 'Soal dihapus.'
          : provider.errorMessage ?? 'Gagal menghapus soal.',
      kind: success ? NeuSnackKind.success : NeuSnackKind.danger,
    );
  }

  void _openDetail(Question question) {
    final id = question.id;
    if (id == null) return;
    Navigator.of(context).pushNamed(
      AppRoutes.questionDetail,
      arguments: QuestionDetailArgs(questionId: id),
    );
  }

  void _openForm() {
    final provider = context.read<QuestionProvider>();
    Navigator.of(context).pushNamed(
      AppRoutes.questionForm,
      arguments: QuestionFormArgs(initialCategory: provider.filter),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuestionProvider>();
    final filtered = provider.filtered;

    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 4),
        child: NeuFab(tooltip: 'Tambah soal', onPressed: _openForm),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            NeuTopBar(title: 'Bank Soal', showBack: !widget.embedded),
            Expanded(
              child: Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.screenPadding,
                      8,
                      AppSpacing.screenPadding,
                      0,
                    ),
                    child: NeuTextField(
                      hint: 'Cari pertanyaan…',
                      controller: _searchController,
                      leading: const Icon(Icons.search_rounded),
                      textInputAction: TextInputAction.search,
                      textCapitalization: TextCapitalization.none,
                      onChanged: provider.setQuery,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 56,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenPadding,
                        vertical: 10,
                      ),
                      children: <Widget>[
                        NeuChip(
                          label: 'Semua · ${provider.totalCount}',
                          selected: provider.filter == null,
                          onTap: () => provider.setFilter(null),
                        ),
                        const SizedBox(width: 10),
                        for (final category
                            in QuestionCategory.values) ...<Widget>[
                          NeuChip(
                            label:
                                '${category.label} · ${provider.countFor(category)}',
                            selected: provider.filter == category,
                            onTap: () => provider.setFilter(category),
                          ),
                          const SizedBox(width: 10),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(child: _buildList(provider, filtered)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(QuestionProvider provider, List<Question> filtered) {
    if (provider.state == LoadState.loading && provider.questions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenPadding),
        child: LoadingView(skeleton: true),
      );
    }

    if (provider.state == LoadState.error && provider.questions.isEmpty) {
      return ErrorView(
        message: provider.errorMessage ?? 'Gagal memuat bank soal.',
        onRetry: provider.load,
      );
    }

    if (filtered.isEmpty) {
      final searching = provider.query.trim().isNotEmpty;
      return EmptyView(
        icon: searching ? Icons.search_off_rounded : Icons.quiz_outlined,
        title: searching
            ? 'Soal tidak ditemukan'
            : 'Belum ada soal di kategori ini',
        message: searching
            ? 'Coba kata kunci lain atau ubah filter kategori.'
            : 'Tambahkan soal baru agar simulasi dapat dimulai.',
        actionLabel: searching ? null : 'Tambah Soal',
        onAction: searching ? null : _openForm,
      );
    }

    return RefreshIndicator(
      color: context.palette.accent,
      backgroundColor: context.palette.background,
      onRefresh: provider.load,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.screenPadding,
          8,
          AppSpacing.screenPadding,
          96,
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final question = filtered[index];
          final id = question.id;

          final card = _QuestionCard(
            question: question,
            onTap: () => _openDetail(question),
            onLongPress: () => _confirmDelete(question),
          );

          if (id == null) return card;

          return Dismissible(
            key: ValueKey<int>(id),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) async {
              return showNeuConfirmDialog(
                context,
                title: 'Hapus soal?',
                message:
                    'Soal ini akan dihapus dari bank soal. Tindakan ini tidak '
                    'dapat dibatalkan.',
                confirmLabel: 'Hapus',
                icon: Icons.delete_outline_rounded,
                destructive: true,
              );
            },
            onDismissed: (_) async {
              final success = await provider.delete(id);
              if (!context.mounted) return;
              showNeuSnackBar(
                context,
                success
                    ? 'Soal dihapus.'
                    : provider.errorMessage ?? 'Gagal menghapus soal.',
                kind: success ? NeuSnackKind.success : NeuSnackKind.danger,
              );
            },
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 24),
              decoration: BoxDecoration(
                color: context.palette.dangerSoft,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Icon(
                Icons.delete_rounded,
                color: context.palette.danger,
                size: 28,
              ),
            ),
            child: card,
          );
        },
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.onTap,
    required this.onLongPress,
  });

  final Question question;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final color = palette.categoryColor(question.category);

    return NeuCard(
      accentStripe: color,
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: 'Soal ${question.category.label}. ${question.text}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CategoryChip(category: question.category),
              const Spacer(),
              Text(
                '#${question.id?.toString().padLeft(2, '0') ?? '-'}',
                style: textTheme.bodySmall?.copyWith(color: palette.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            question.text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Kunci: ${question.correctLetter} · diperbarui '
            '${formatDateShort(question.updatedAt)}',
            style: textTheme.bodySmall?.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}
