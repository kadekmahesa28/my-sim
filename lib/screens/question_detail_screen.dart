import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_routes.dart';
import '../logic/formatters.dart';
import '../models/question.dart';
import '../models/route_args.dart';
import '../providers/load_state.dart';
import '../providers/question_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../widgets/category_chip.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_dialog.dart';
import '../widgets/neu/neu_icon_button.dart';
import '../widgets/neu/neu_option_tile.dart';
import '../widgets/neu/neu_snackbar.dart';
import '../widgets/neu/neu_top_bar.dart';
import '../widgets/state_views.dart';

class QuestionDetailScreen extends StatefulWidget {
  const QuestionDetailScreen({super.key, required this.questionId});

  final int questionId;

  @override
  State<QuestionDetailScreen> createState() => _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends State<QuestionDetailScreen> {
  bool _deleting = false;

  Future<void> _delete(Question question) async {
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

    setState(() => _deleting = true);
    final success = await provider.delete(id);
    if (!mounted) return;
    setState(() => _deleting = false);

    showNeuSnackBar(
      context,
      success
          ? 'Soal dihapus.'
          : provider.errorMessage ?? 'Gagal menghapus soal.',
      kind: success ? NeuSnackKind.success : NeuSnackKind.danger,
    );
    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuestionProvider>();
    final question = provider.byId(widget.questionId);

    if (_deleting) {
      return const Scaffold(body: SafeArea(child: LoadingView()));
    }

    if (question == null) {
      if (provider.state == LoadState.loading) {
        return const Scaffold(body: SafeArea(child: LoadingView()));
      }
      if (provider.state == LoadState.error) {
        return Scaffold(
          body: SafeArea(
            child: ErrorView(
              message: provider.errorMessage ?? 'Gagal memuat soal.',
              onRetry: provider.load,
            ),
          ),
        );
      }
      return Scaffold(
        body: SafeArea(
          child: EmptyView(
            icon: Icons.search_off_rounded,
            title: 'Soal tidak ditemukan',
            message: 'Soal mungkin sudah dihapus dari bank soal.',
            actionLabel: 'Kembali',
            onAction: () => Navigator.of(context).pop(),
          ),
        ),
      );
    }

    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            NeuTopBar(
              title: 'Detail Soal',
              actions: <Widget>[
                NeuIconButton(
                  icon: Icons.edit_rounded,
                  tooltip: 'Edit soal',
                  onPressed: () => Navigator.of(context).pushNamed(
                    AppRoutes.questionForm,
                    arguments: QuestionFormArgs(question: question),
                  ),
                ),
                NeuIconButton(
                  icon: Icons.delete_rounded,
                  tooltip: 'Hapus soal',
                  color: palette.danger,
                  onPressed: () => _delete(question),
                ),
              ],
            ),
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
                    NeuOptionTile(
                      label: String.fromCharCode(65 + index),
                      text: question.options[index],
                      state: index == question.correctIndex
                          ? NeuOptionState.key
                          : NeuOptionState.inactive,
                      caption: index == question.correctIndex ? 'Kunci' : null,
                    ),
                    if (index < 3) const SizedBox(height: 14),
                  ],
                  const SizedBox(height: AppSpacing.cardGap),
                  NeuCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.lightbulb_rounded,
                              size: 20,
                              color: palette.accent,
                            ),
                            const SizedBox(width: 8),
                            Text('Pembahasan', style: textTheme.titleMedium),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          question.explanation,
                          style: textTheme.bodyMedium?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Dibuat ${formatDateShort(question.createdAt)} · '
                    'Diubah ${formatDateShort(question.updatedAt)}',
                    textAlign: TextAlign.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: palette.textMuted,
                    ),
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
