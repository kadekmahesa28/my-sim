import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../logic/exam_rules.dart';
import '../providers/history_provider.dart';
import '../providers/load_state.dart';
import '../providers/theme_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../theme/neu_shadows.dart';
import '../widgets/neu/neu_button.dart';
import '../widgets/neu/neu_card.dart';
import '../widgets/neu/neu_dialog.dart';
import '../widgets/neu/neu_icon_badge.dart';
import '../widgets/neu/neu_pressable.dart';
import '../widgets/neu/neu_snackbar.dart';
import '../widgets/neu/neu_surface.dart';
import '../widgets/neu/neu_top_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '1.0.0 (1)';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final history = context.read<HistoryProvider>();
      if (history.state == LoadState.idle) {
        history.load();
      }
    });
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    var text = _version;
    try {
      final info = await PackageInfo.fromPlatform();
      text = '${info.version} (${info.buildNumber})';
    } catch (_) {
      // Plugin tidak tersedia (mis. widget test): pakai versi bawaan.
    }
    if (!mounted || text == _version) return;
    setState(() => _version = text);
  }

  Future<void> _confirmClearHistory() async {
    final history = context.read<HistoryProvider>();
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

    final success = await history.clearAll();
    if (!mounted) return;
    showNeuSnackBar(
      context,
      success
          ? 'Semua riwayat dihapus.'
          : history.errorMessage ?? 'Gagal menghapus riwayat.',
      kind: success ? NeuSnackKind.success : NeuSnackKind.danger,
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final history = context.watch<HistoryProvider>();
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final total = ExamRules.totalQuestions;
    final minCorrect = ExamRules.minCorrectToPass(total);
    final loadingHistory =
        history.state == LoadState.loading && history.results.isEmpty;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            NeuTopBar(title: 'Pengaturan', showBack: !widget.embedded),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screenPadding,
                  AppSpacing.xs,
                  AppSpacing.screenPadding,
                  AppSpacing.xl,
                ),
                children: <Widget>[
                  _AppIdentityCard(version: _version),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Tampilan', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  NeuCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Tema tampilan', style: textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Pilih mode terang, gelap, atau ikuti sistem '
                          'perangkat.',
                          style: textTheme.bodySmall?.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _ThemeChoice(
                                icon: Icons.brightness_auto_rounded,
                                label: 'Sistem',
                                selected:
                                    themeProvider.mode == ThemeMode.system,
                                onTap: () =>
                                    themeProvider.setMode(ThemeMode.system),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ThemeChoice(
                                icon: Icons.light_mode_rounded,
                                label: 'Terang',
                                selected: themeProvider.mode == ThemeMode.light,
                                onTap: () =>
                                    themeProvider.setMode(ThemeMode.light),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ThemeChoice(
                                icon: Icons.dark_mode_rounded,
                                label: 'Gelap',
                                selected: themeProvider.mode == ThemeMode.dark,
                                onTap: () =>
                                    themeProvider.setMode(ThemeMode.dark),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Aturan simulasi', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  NeuCard(
                    child: Column(
                      children: <Widget>[
                        _RuleRow(
                          icon: Icons.quiz_rounded,
                          title: 'Jumlah soal',
                          value:
                              '$total soal '
                              '(${ExamRules.questionsPerCategory} per kategori)',
                        ),
                        const SizedBox(height: 14),
                        _RuleRow(
                          icon: Icons.timer_rounded,
                          title: 'Batas waktu',
                          value: '${ExamRules.durationMinutes} menit',
                        ),
                        const SizedBox(height: 14),
                        _RuleRow(
                          icon: Icons.verified_rounded,
                          title: 'Batas lulus',
                          value:
                              '≥ $minCorrect benar (${ExamRules.passPercent}%)',
                        ),
                        const SizedBox(height: 14),
                        const _RuleRow(
                          icon: Icons.remove_circle_outline_rounded,
                          title: 'Soal kosong',
                          value: 'Dihitung salah',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text('Data & privasi', style: textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  NeuCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const NeuIconBadge(
                          icon: Icons.cloud_off_rounded,
                          size: 42,
                          iconSize: 21,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                'Tersimpan offline',
                                style: textTheme.titleMedium?.copyWith(
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Bank soal dan riwayat skor disimpan di '
                                'perangkat ini. Tidak ada data pribadi yang '
                                'dikumpulkan.',
                                style: textTheme.bodySmall?.copyWith(
                                  color: palette.textSecondary,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  NeuButton(
                    label: 'Hapus semua riwayat skor',
                    icon: Icons.delete_sweep_rounded,
                    variant: NeuButtonVariant.danger,
                    expand: true,
                    onPressed: history.results.isEmpty
                        ? null
                        : _confirmClearHistory,
                  ),
                  if (loadingHistory) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      'Memuat riwayat…',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textMuted,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: Text(
                      'SimTeori · Simulasi Ujian Teori SIM',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: palette.textMuted,
                      ),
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

class _AppIdentityCard extends StatelessWidget {
  const _AppIdentityCard({required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return NeuCard(
      depth: NeuDepth.lg,
      radius: AppRadius.xl,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/branding/icon_legacy.png',
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              semanticLabel: 'Logo SimTeori',
              errorBuilder: (context, error, stackTrace) => Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: palette.surfaceDeep,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  Icons.traffic_rounded,
                  size: 32,
                  color: palette.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('SimTeori', style: textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  'Simulasi Ujian Teori SIM',
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                NeuSurface(
                  depth: NeuDepth.sm,
                  radius: AppRadius.pill,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.info_outline_rounded,
                        size: 14,
                        color: palette.accent,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          'Versi $version',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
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
    );
  }
}

class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: selected,
      label: 'Tema $label',
      onTap: onTap,
      excludeSemantics: true,
      child: NeuPressable(
        onTap: onTap,
        builder: (context, pressed) {
          final active = selected || pressed;
          return NeuSurface(
            depth: active ? NeuDepth.insetSm : NeuDepth.sm,
            radius: AppRadius.md,
            color: active ? palette.surfaceDeep : palette.surface,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(
                  icon,
                  size: 22,
                  color: active ? palette.accent : palette.textSecondary,
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: textTheme.labelMedium?.copyWith(
                      color: active ? palette.accent : palette.textSecondary,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: palette.surfaceDeep,
            shape: BoxShape.circle,
            boxShadow: raised(palette, NeuDepth.sm),
          ),
          child: Icon(icon, size: 18, color: palette.accent),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: textTheme.bodySmall?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
