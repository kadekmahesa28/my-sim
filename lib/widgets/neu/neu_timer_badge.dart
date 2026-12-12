import 'package:material_ui/material_ui.dart';

import '../../logic/formatters.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_theme.dart';
import '../../theme/neu_shadows.dart';
import 'neu_inset.dart';
import 'neu_surface.dart';

class NeuTimerBadge extends StatefulWidget {
  const NeuTimerBadge({super.key, required this.remaining});

  final Duration remaining;

  @override
  State<NeuTimerBadge> createState() => _NeuTimerBadgeState();
}

class _NeuTimerBadgeState extends State<NeuTimerBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  );
  bool _pulsing = false;

  bool get _isDanger => widget.remaining.inSeconds < 60;
  bool get _isWarning => widget.remaining.inSeconds < 300;
  bool get _shouldPulse => _isDanger;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncPulse();
  }

  @override
  void didUpdateWidget(NeuTimerBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncPulse();
  }

  void _syncPulse() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final shouldPulse = _shouldPulse && !reduceMotion;
    if (shouldPulse && !_pulsing) {
      _pulse.repeat(reverse: true);
      _pulsing = true;
    } else if (!shouldPulse && _pulsing) {
      _pulse
        ..stop()
        ..value = 1;
      _pulsing = false;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final color = _isDanger
        ? palette.danger
        : _isWarning
        ? palette.warning
        : palette.textPrimary;
    final background = _isDanger
        ? palette.dangerSoft
        : _isWarning
        ? palette.warningSoft
        : palette.surface;

    final badge = NeuSurface(
      depth: NeuDepth.sm,
      radius: AppRadius.pill,
      color: background,
      height: AppSpacing.timerBadgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.timer_rounded, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            formatMmSs(widget.remaining),
            style: textTheme.titleMedium?.copyWith(
              color: color,
              fontFeatures: kTabularFigures,
            ),
          ),
        ],
      ),
    );

    return Semantics(
      label: 'Sisa waktu ${formatMmSs(widget.remaining)}',
      child: ExcludeSemantics(
        child: reduceMotion || !_shouldPulse
            ? badge
            : AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) {
                  return Opacity(
                    opacity: 0.6 + 0.4 * _pulse.value,
                    child: child,
                  );
                },
                child: badge,
              ),
      ),
    );
  }
}

class NeuTimeProgressBar extends StatelessWidget {
  const NeuTimeProgressBar({
    super.key,
    required this.remaining,
    required this.total,
    this.height = 6,
  });

  final Duration remaining;
  final Duration total;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final totalSeconds = total.inSeconds;
    final fraction = totalSeconds <= 0
        ? 0.0
        : (remaining.inSeconds / totalSeconds).clamp(0.0, 1.0);

    final color = remaining.inSeconds < 60
        ? palette.danger
        : remaining.inSeconds < 300
        ? palette.warning
        : palette.accent;

    return NeuInset(
      radius: height / 2,
      depth: NeuDepth.insetSm,
      height: height,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: fraction),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        builder: (context, value, _) {
          return Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: value,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
