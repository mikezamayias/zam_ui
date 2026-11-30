part of '../components.dart';

/// One destination of a [ZamNavigationBar]: an icon and a label.
@immutable
class ZamNavigationDestination {
  /// Creates a [ZamNavigationDestination].
  const ZamNavigationDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
  });

  /// The icon shown while the destination is not selected.
  ///
  /// The bar sizes and colors it through [IconTheme], so an [Icon] needs no
  /// size or color of its own.
  final Widget icon;

  /// The icon shown while the destination is selected.
  ///
  /// Defaults to [icon].
  final Widget? selectedIcon;

  /// The label under the icon, also read by screen readers.
  final String label;
}
