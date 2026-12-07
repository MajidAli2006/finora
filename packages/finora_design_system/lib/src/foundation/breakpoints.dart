/// Material window size classes, used to pick navigation and layout.
enum WindowSizeClass {
  /// Phones in portrait: bottom navigation, single column.
  compact,

  /// Large phones landscape, small tablets: navigation rail.
  medium,

  /// Tablets and desktops: persistent sidebar, multi-column.
  expanded;

  static const double mediumMin = 600;
  static const double expandedMin = 1000;

  static WindowSizeClass fromWidth(double width) {
    if (width >= expandedMin) return WindowSizeClass.expanded;
    if (width >= mediumMin) return WindowSizeClass.medium;
    return WindowSizeClass.compact;
  }

  bool get isCompact => this == WindowSizeClass.compact;

  bool get isAtLeastMedium => index >= WindowSizeClass.medium.index;

  bool get isExpanded => this == WindowSizeClass.expanded;
}
