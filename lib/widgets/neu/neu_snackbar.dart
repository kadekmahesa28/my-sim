import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

enum NeuSnackKind { info, success, danger, warning }

void showNeuSnackBar(
  BuildContext context,
  String message, {
  NeuSnackKind kind = NeuSnackKind.info,
}) {
  final palette = context.palette;
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();

  final icon = switch (kind) {
    NeuSnackKind.info => Icons.info_rounded,
    NeuSnackKind.success => Icons.check_circle_rounded,
    NeuSnackKind.danger => Icons.error_rounded,
    NeuSnackKind.warning => Icons.warning_amber_rounded,
  };

  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 3),
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(20),
      backgroundColor: palette.textPrimary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Row(
        children: <Widget>[
          Icon(icon, size: 20, color: palette.background),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: palette.background,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
