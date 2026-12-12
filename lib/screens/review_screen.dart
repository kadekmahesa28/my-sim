import 'package:material_ui/material_ui.dart';

import '../models/answer_record.dart';
import '../models/route_args.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/neu_shadows.dart';
import '../widgets/category_chip.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_chip.dart';
import '../widgets/neu/neu_inset.dart';
import '../widgets/neu/neu_option_tile.dart';
import '../widgets/neu/neu_top_bar.dart';
import '../widgets/state_views.dart';

enum _ReviewFilter { semua, salah, kosong, benar }

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key, required this.args});

  final ReviewScreenArgs args;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  _ReviewFilter _filter = _ReviewFilter.semua;

  bool _matches(AnswerRecord record) {
    return switch (_filter) {
      _ReviewFilter.semua => true,
      _ReviewFilter.salah => record.isAnswered && !record.isCorrect,
      _ReviewFilter.kosong => !record.isAnswered,
      _ReviewFilter.benar => record.isCorrect,
    };
  }

  @override
  Widget build(BuildContext context) {
    final answers = widget.args.answers;
    final correct = answers.where((answer) => answer.isCorrect).length;
    final unanswered = answers.where((answer) => !answer.isAnswered).length;
    final wrong = answers.length - correct - unanswered;
    final filtered = answers.where(_matches).toList(growable: false);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const NeuTopBar(title: 'Pembahasan'),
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
                    label: 'Semua (${answers.length})',
                    selected: _filter == _ReviewFilter.semua,
                    onTap: () => setState(() => _filter = _ReviewFilter.semua),
                  ),
                  const SizedBox(width: 10),
                  NeuChip(
                    label: 'Salah ($wrong)',
                    selected: _filter == _ReviewFilter.salah,
                    onTap: () => setState(() => _filter = _ReviewFilter.salah),
                  ),
                  const SizedBox(width: 10),
                  NeuChip(
                    label: 'Kosong ($unanswered)',
                    selected: _filter == _ReviewFilter.kosong,
                    onTap: () => setState(() => _filter = _ReviewFilter.kosong),
                  ),
                  const SizedBox(width: 10),
                  NeuChip(
                    label: 'Benar ($correct)',
                    selected: _filter == _ReviewFilter.benar,
                    onTap: () => setState(() => _filter = _ReviewFilter.benar),
                  ),
                ],
              ),
            ),
            Expanded(
              child: filtered.isEmpty
                  ? _emptyView()
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.screenPadding,
                        12,
                        AppSpacing.screenPadding,
                        AppSpacing.xl,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.cardGap),
                      itemBuilder: (context, index) {
                        return _AnswerCard(record: filtered[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyView() {
    final (icon, title, message) = switch (_filter) {
      _ReviewFilter.salah => (
        Icons.emoji_events_outlined,
        'Tidak ada soal yang salah. Mantap!',
        'Semua soal yang dijawab sudah benar.',
      ),
      _ReviewFilter.kosong => (
        Icons.task_alt_rounded,
        'Semua soal terjawab',
        'Tidak ada jawaban kosong pada sesi ini.',
      ),
      _ReviewFilter.benar => (
        Icons.lightbulb_outline_rounded,
        'Belum ada jawaban benar',
        'Pelajari pembahasan lalu coba simulasi lagi.',
      ),
      _ReviewFilter.semua => (
        Icons.quiz_outlined,
        'Tidak ada jawaban',
        'Pembahasan belum tersedia untuk sesi ini.',
      ),
    };
    return EmptyView(icon: icon, title: title, message: message);
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.record});

  final AnswerRecord record;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final statusColor = !record.isAnswered
        ? palette.textMuted
        : record.isCorrect
        ? palette.success
        : palette.danger;
    final statusLabel = !record.isAnswered
        ? 'Tidak dijawab'
        : record.isCorrect
        ? 'Benar'
        : 'Salah';
    final statusIcon = !record.isAnswered
        ? Icons.remove_circle_outline_rounded
        : record.isCorrect
        ? Icons.check_circle_rounded
        : Icons.cancel_rounded;

    return NeuCard(
      accentStripe: statusColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text('No. ${record.orderNo}', style: textTheme.labelLarge),
              const SizedBox(width: 10),
              CategoryChip(category: record.category),
              const Spacer(),
              Icon(statusIcon, size: 16, color: statusColor),
              const SizedBox(width: 4),
              Text(
                statusLabel,
                style: textTheme.bodySmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(record.questionText, style: textTheme.bodyLarge),
          if (!record.isAnswered) ...<Widget>[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: palette.neutralSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Kamu tidak menjawab soal ini',
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          for (var index = 0; index < 4; index++) ...<Widget>[
            _buildOption(context, index),
            if (index < 3) const SizedBox(height: 10),
          ],
          if (record.explanation.trim().isNotEmpty) ...<Widget>[
            const SizedBox(height: 14),
            NeuInset(
              radius: 16,
              depth: NeuDepth.insetSm,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.lightbulb_rounded,
                        size: 18,
                        color: palette.accent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Pembahasan',
                        style: textTheme.labelLarge?.copyWith(
                          color: palette.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    record.explanation,
                    style: textTheme.bodyMedium?.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOption(BuildContext context, int index) {
    final isKey = index == record.correctIndex;
    final isSelected = index == record.selectedIndex;

    final (state, caption) = isKey && isSelected
        ? (NeuOptionState.correct, 'Benar')
        : isKey
        ? (NeuOptionState.key, 'Kunci')
        : isSelected
        ? (NeuOptionState.wrong, 'Jawabanmu · Salah')
        : (NeuOptionState.inactive, null);

    return NeuOptionTile(
      label: String.fromCharCode(65 + index),
      text: record.options[index],
      state: state,
      caption: caption,
      compact: true,
    );
  }
}
