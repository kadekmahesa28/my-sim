import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import 'neu_icon_button.dart';

class NeuTopBar extends StatelessWidget implements PreferredSizeWidget {
  const NeuTopBar({
    super.key,
    required this.title,
    this.showBack = true,
    this.onBack,
    this.actions = const <Widget>[],
    this.height = 64,
  });

  final String title;
  final bool showBack;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenPadding,
        ),
        child: Row(
          children: <Widget>[
            if (showBack) ...<Widget>[
              NeuIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Kembali',
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            if (actions.isNotEmpty) ...<Widget>[
              const SizedBox(width: 8),
              for (final action in actions.take(2)) ...<Widget>[
                action,
                const SizedBox(width: 8),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
