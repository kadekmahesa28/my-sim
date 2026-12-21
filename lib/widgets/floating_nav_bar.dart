import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/neu_shadows.dart';
import 'neu/neu_pressable.dart';
import 'neu/neu_surface.dart';

class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Navigasi bawah melayang bergaya neumorphism.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return NeuSurface(
      depth: NeuDepth.lg,
      radius: AppRadius.xl,
      color: palette.surface,
      padding: const EdgeInsets.all(8),
      child: Row(
        children: <Widget>[
          for (var index = 0; index < destinations.length; index++)
            Expanded(
              child: _NavItem(
                destination: destinations[index],
                selected: index == selectedIndex,
                onTap: () => onSelect(index),
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      onTap: onTap,
      excludeSemantics: true,
      child: NeuPressable(
        onTap: onTap,
        builder: (context, pressed) {
          final active = selected || pressed;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: NeuSurface(
              depth: active ? NeuDepth.insetSm : NeuDepth.flat,
              radius: 22,
              color: active ? palette.surfaceDeep : palette.surface,
              height: 54,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  AnimatedSwitcher(
                    duration: reduceMotion
                        ? Duration.zero
                        : const Duration(milliseconds: 160),
                    switchInCurve: Curves.easeOut,
                    switchOutCurve: Curves.easeIn,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: ScaleTransition(scale: animation, child: child),
                    ),
                    child: Icon(
                      selected ? destination.activeIcon : destination.icon,
                      key: ValueKey<bool>(selected),
                      size: 23,
                      color: selected ? palette.accent : palette.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        destination.label,
                        maxLines: 1,
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 10.5,
                          height: 1.1,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: selected
                              ? palette.accent
                              : palette.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
