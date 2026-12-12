import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_radius.dart';
import '../../theme/neu_shadows.dart';
import 'neu_button.dart';
import 'neu_inset.dart';
import 'neu_surface.dart';

Future<bool> showNeuConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Ya',
  String cancelLabel = 'Batal',
  IconData icon = Icons.help_outline_rounded,
  bool destructive = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return _NeuDialogShell(
        icon: icon,
        destructive: destructive,
        title: title,
        message: message,
        actions: <Widget>[
          Expanded(
            child: NeuButton(
              label: cancelLabel,
              variant: NeuButtonVariant.secondary,
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NeuButton(
              label: confirmLabel,
              variant: destructive
                  ? NeuButtonVariant.danger
                  : NeuButtonVariant.primary,
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ),
        ],
      );
    },
  );
  return result ?? false;
}

Future<void> showNeuInfoDialog(
  BuildContext context, {
  required String title,
  required String message,
  String buttonLabel = 'Mengerti',
  IconData icon = Icons.info_outline_rounded,
  bool warning = false,
  bool barrierDismissible = true,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (dialogContext) {
      return _NeuDialogShell(
        icon: icon,
        warning: warning,
        title: title,
        message: message,
        actions: <Widget>[
          Expanded(
            child: NeuButton(
              label: buttonLabel,
              variant: NeuButtonVariant.primary,
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ),
        ],
      );
    },
  );
}

class _NeuDialogShell extends StatelessWidget {
  const _NeuDialogShell({
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    this.destructive = false,
    this.warning = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;
  final bool destructive;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final color = destructive
        ? palette.danger
        : warning
        ? palette.warning
        : palette.accent;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: NeuSurface(
          depth: NeuDepth.lg,
          radius: AppRadius.lg,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              SizedBox(
                width: 64,
                height: 64,
                child: NeuInset(
                  radius: 32,
                  depth: NeuDepth.insetSm,
                  child: Icon(icon, size: 30, color: color),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Row(children: actions),
            ],
          ),
        ),
      ),
    );
  }
}
