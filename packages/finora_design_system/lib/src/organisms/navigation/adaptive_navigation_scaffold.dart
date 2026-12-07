import 'dart:ui' show ImageFilter;

import 'package:finora_design_system/src/foundation/breakpoints.dart';
import 'package:finora_design_system/src/foundation/finora_layout.dart';
import 'package:finora_design_system/src/organisms/navigation/navigation_item.dart';
import 'package:finora_design_system/src/theme/theme_context.dart';
import 'package:finora_design_system/src/tokens/finora_motion.dart';
import 'package:finora_design_system/src/tokens/finora_radii.dart';
import 'package:finora_design_system/src/tokens/finora_shadows.dart';
import 'package:finora_design_system/src/tokens/finora_spacing.dart';
import 'package:flutter/material.dart';

/// A floating glass dock on phones, a rail on medium windows and a full
/// sidebar on expanded ones. [body] is the current branch of the app's shell
/// route; on phones it extends under the dock, so scroll views end with a
/// `SliverBottomSpacer`.
final class AdaptiveNavigationScaffold extends StatelessWidget {
  const AdaptiveNavigationScaffold({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.body,
    super.key,
    this.header,
    this.sidebarFooter,
    this.floatingActionButton,
  });

  final List<FinoraNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget body;

  /// Brand block shown at the top of the rail and sidebar.
  final Widget? header;
  final Widget? sidebarFooter;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    final sizeClass = FinoraLayout.of(context).sizeClass;
    return switch (sizeClass) {
      WindowSizeClass.compact => Scaffold(
        extendBody: true,
        body: body,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: _FloatingDock(
          child: NavigationBar(
            selectedIndex: selectedIndex,
            onDestinationSelected: onSelected,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            animationDuration: FinoraMotion.medium,
            destinations: [
              for (final item in items)
                NavigationDestination(
                  icon: _BadgedIcon(icon: item.icon, badge: item.badge),
                  selectedIcon: _BadgedIcon(
                    icon: item.selectedIcon,
                    badge: item.badge,
                  ),
                  label: item.label,
                ),
            ],
          ),
        ),
      ),
      WindowSizeClass.medium => Scaffold(
        floatingActionButton: floatingActionButton,
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelected,
              leading: header == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(bottom: FinoraSpacing.lg),
                      child: header,
                    ),
              groupAlignment: -0.9,
              destinations: [
                for (final item in items)
                  NavigationRailDestination(
                    icon: _BadgedIcon(icon: item.icon, badge: item.badge),
                    selectedIcon: _BadgedIcon(
                      icon: item.selectedIcon,
                      badge: item.badge,
                    ),
                    label: Text(item.label),
                  ),
              ],
            ),
            const VerticalDivider(),
            Expanded(child: body),
          ],
        ),
      ),
      WindowSizeClass.expanded => Scaffold(
        floatingActionButton: floatingActionButton,
        body: Row(
          children: [
            _Sidebar(
              items: items,
              selectedIndex: selectedIndex,
              onSelected: onSelected,
              header: header,
              footer: sidebarFooter,
            ),
            const VerticalDivider(),
            Expanded(child: body),
          ],
        ),
      ),
    };
  }
}

/// Translucent, blurred pill that hovers above the content.
/// Lets a page inside the shell keep its own floating action button clear
/// of the dock.
abstract final class FloatingDock {
  /// A location for a page's floating action button that sits just above
  /// the dock in compact windows, and above the system inset elsewhere.
  ///
  /// The shell extends the page body behind the dock, so the body's bottom
  /// padding is exactly the height the dock occupies.
  static FloatingActionButtonLocation floatingActionButtonLocation(
    BuildContext context,
  ) => _AboveDockLocation(
    clearance: MediaQuery.paddingOf(context).bottom + FinoraSpacing.md,
  );
}

@immutable
class _AboveDockLocation extends StandardFabLocation with FabEndOffsetX {
  const _AboveDockLocation({required this.clearance});

  final double clearance;

  @override
  double getOffsetY(
    ScaffoldPrelayoutGeometry scaffoldGeometry,
    double adjustment,
  ) =>
      scaffoldGeometry.scaffoldSize.height -
      scaffoldGeometry.floatingActionButtonSize.height -
      clearance;

  @override
  bool operator ==(Object other) =>
      other is _AboveDockLocation && other.clearance == clearance;

  @override
  int get hashCode => clearance.hashCode;
}

class _FloatingDock extends StatelessWidget {
  const _FloatingDock({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: FinoraSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: FinoraSpacing.lg),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: FinoraRadii.hero,
            boxShadow: FinoraShadows.raised(colors.shadow),
          ),
          child: ClipRRect(
            borderRadius: FinoraRadii.hero,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.surface.withValues(
                    alpha: context.isDark ? 0.82 : 0.86,
                  ),
                  borderRadius: FinoraRadii.hero,
                  border: Border.all(
                    color: colors.border.withValues(alpha: 0.7),
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.header,
    this.footer,
  });

  final List<FinoraNavigationItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: context.dsL10n.navigationMenu,
      child: ColoredBox(
        color: colors.surface,
        child: SizedBox(
          width: 264,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(FinoraSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (header != null) ...[
                    header!,
                    const SizedBox(height: FinoraSpacing.xxl),
                  ],
                  for (final (i, item) in items.indexed)
                    _SidebarTile(
                      item: item,
                      selected: i == selectedIndex,
                      onTap: () => onSelected(i),
                    ),
                  const Spacer(),
                  ?footer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final FinoraNavigationItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.finoraColors;
    final foreground = selected ? colors.accent : colors.textSecondary;
    return Padding(
      padding: const EdgeInsets.only(bottom: FinoraSpacing.xs),
      child: Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: FinoraRadii.control,
          child: AnimatedContainer(
            duration: FinoraMotion.medium,
            curve: FinoraMotion.standard,
            padding: const EdgeInsets.symmetric(
              horizontal: FinoraSpacing.md,
              vertical: FinoraSpacing.md,
            ),
            decoration: BoxDecoration(
              color: selected ? colors.accentSoft : Colors.transparent,
              borderRadius: FinoraRadii.control,
            ),
            child: Row(
              spacing: FinoraSpacing.md,
              children: [
                _BadgedIcon(
                  icon: selected ? item.selectedIcon : item.icon,
                  badge: item.badge,
                  color: foreground,
                ),
                Expanded(
                  child: Text(
                    item.label,
                    style: context.textTheme.labelLarge?.copyWith(
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgedIcon extends StatelessWidget {
  const _BadgedIcon({required this.icon, required this.badge, this.color});

  final IconData icon;
  final bool badge;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Icon(icon, color: color);
    if (!badge) return iconWidget;
    return Badge(
      backgroundColor: context.finoraColors.expense,
      smallSize: 8,
      child: iconWidget,
    );
  }
}
