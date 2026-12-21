import 'package:flutter/semantics.dart';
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
    this.prominent = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;

  /// Jika true, item ditampilkan sebagai tombol aksen yang lebih besar dan
  /// menonjol ke atas dari bilah navigasi.
  final bool prominent;
}

/// Navigasi bawah melayang bergaya neumorphism.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  static const double _barHeight = 54;
  static const double _barPadding = 8;
  static const double _prominentLift = 16;
  static const double _prominentSize = 78;
  static const double _prominentReserve = 90;

  final List<NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final prominentIndex = destinations.indexWhere(
      (destination) => destination.prominent,
    );

    if (prominentIndex < 0 || destinations.length < 2) {
      return _buildBar(context, null);
    }

    const barHeight = _barHeight + _barPadding * 2;

    return SizedBox(
      width: double.infinity,
      height: _prominentLift + barHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final regularSlots = destinations.length - 1;
          final innerWidth = (constraints.maxWidth - _barPadding * 2).clamp(
            0.0,
            double.infinity,
          );
          final regularSlotWidth =
              (innerWidth - _prominentReserve) / regularSlots;
          final prominentCenter =
              _barPadding +
              prominentIndex * regularSlotWidth +
              _prominentReserve / 2;

          return Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                top: _prominentLift,
                child: _buildBar(context, prominentIndex),
              ),
              Positioned(
                top: 0,
                left: prominentCenter - _prominentSize / 2,
                width: _prominentSize,
                height: _prominentSize,
                child: _NavItem(
                  destination: destinations[prominentIndex],
                  selected: prominentIndex == selectedIndex,
                  order: prominentIndex,
                  onTap: () => onSelect(prominentIndex),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBar(BuildContext context, int? prominentIndex) {
    final palette = context.palette;

    return NeuSurface(
      depth: NeuDepth.lg,
      radius: AppRadius.xl,
      color: palette.surface,
      padding: const EdgeInsets.all(_barPadding),
      child: Row(
        children: <Widget>[
          for (var index = 0; index < destinations.length; index++)
            if (index == prominentIndex)
              const SizedBox(width: _prominentReserve, height: _barHeight)
            else
              Expanded(
                child: _NavItem(
                  destination: destinations[index],
                  selected: index == selectedIndex,
                  order: index,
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
    required this.order,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final int order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      sortKey: OrdinalSortKey(order.toDouble()),
      button: true,
      selected: selected,
      label: destination.label,
      onTap: onTap,
      excludeSemantics: true,
      child: NeuPressable(
        onTap: onTap,
        builder: (context, pressed) {
          if (destination.prominent) {
            return _buildProminent(context, pressed);
          }
          return _buildRegular(context, pressed);
        },
      ),
    );
  }

  Widget _buildProminent(BuildContext context, bool pressed) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 160);

    return NeuSurface(
      depth: pressed ? NeuDepth.insetMd : NeuDepth.flat,
      radius: AppRadius.pill,
      color: pressed ? palette.accent.withValues(alpha: 0.92) : palette.accent,
      shadows: pressed
          ? null
          : <BoxShadow>[
              BoxShadow(
                color: Color.alphaBlend(
                  palette.accent.withValues(alpha: 0.34),
                  palette.shadowDark,
                ),
                offset: const Offset(0, 8),
                blurRadius: 18,
              ),
              BoxShadow(
                color: palette.shadowLight,
                offset: const Offset(-5, -5),
                blurRadius: 12,
              ),
            ],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          AnimatedSwitcher(
            duration: duration,
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            ),
            child: Icon(
              selected ? destination.activeIcon : destination.icon,
              key: ValueKey<bool>(selected),
              size: 29,
              color: palette.onAccent,
            ),
          ),
          const SizedBox(height: 2),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                destination.label,
                maxLines: 1,
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 11.5,
                  height: 1.05,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                  color: palette.onAccent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 3),
          AnimatedOpacity(
            duration: duration,
            opacity: selected ? 1 : 0,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: palette.onAccent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegular(BuildContext context, bool pressed) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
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
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: selected ? palette.accent : palette.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
