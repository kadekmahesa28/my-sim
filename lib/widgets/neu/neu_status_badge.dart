import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';

enum NeuStatusKind { lulus, tidakLulus, waktuHabis }

class NeuStatusBadge extends StatelessWidget {
  const NeuStatusBadge({super.key, required this.status, this.compact = false});

  final NeuStatusKind status;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final (label, icon, color, background) = switch (status) {
      NeuStatusKind.lulus => (
        'LULUS',
        Icons.verified_rounded,
        palette.success,
        palette.successSoft,
      ),
      NeuStatusKind.tidakLulus => (
        'TIDAK LULUS',
        Icons.block_rounded,
        palette.danger,
        palette.dangerSoft,
      ),
      NeuStatusKind.waktuHabis => (
        'WAKTU HABIS',
        Icons.timer_off_rounded,
        palette.warning,
        palette.warningSoft,
      ),
    };

    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: Container(
          height: compact ? 26 : 28,
          padding: EdgeInsets.symmetric(horizontal: compact ? 9 : 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: compact ? 13 : 15, color: color),
              SizedBox(width: compact ? 4 : 6),
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: compact ? 11 : 12,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
