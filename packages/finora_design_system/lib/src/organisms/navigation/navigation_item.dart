import 'package:flutter/widgets.dart';

/// A top-level destination. The app maps these onto routes; the design
/// system only renders them.
@immutable
final class FinoraNavigationItem {
  const FinoraNavigationItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badge = false,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final bool badge;
}
