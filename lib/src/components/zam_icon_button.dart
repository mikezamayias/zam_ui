part of '../components.dart';

/// Icon button component requiring semantic labels for interactive instances.
///
/// It draws [icon] in a [ZamButton] frame of the given [variant], and its
/// hit area is always at least the platform's minimum tap target:
///
/// * iOS: a 44 square on the theme's large radius, the HIG minimum tap
///   target.
/// * Android: a 40 circle inside a 48 hit area, as an M3 icon button.
class ZamIconButton extends StatelessWidget {
  /// Creates a [ZamIconButton].
  const ZamIconButton({
    required this.icon,
    super.key,
    this.onPressed,
    this.variant = ZamButtonVariant.ghost,
    this.size,
    this.semanticLabel,
  }) : assert(
         onPressed == null || semanticLabel != null,
         'Interactive ZamIconButton instances must provide semanticLabel.',
       );

  /// Icon widget to display.
  final Widget icon;

  /// Callback executed when pressed.
  final VoidCallback? onPressed;

  /// Visual variant style.
  final ZamButtonVariant variant;

  /// Custom dimension (width and height) of the drawn button. The hit area
  /// stays at least the minimum tap target.
  final double? size;

  /// Accessibility semantic label.
  final String? semanticLabel;

  // material/icon_button.dart _IconButtonDefaultsM3 minimumSize Size(40, 40).
  // ponytail: moves into ZamPlatformMetrics as iconButtonSize.
  static const double _androidDimension = 40;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final ios = theme.platform == ZamPlatform.ios;
    final dimension =
        size ?? (ios ? theme.metrics.minTapTarget : _androidDimension);

    return ZamButton(
      label: semanticLabel,
      onPressed: onPressed,
      variant: variant,
      width: dimension,
      height: dimension,
      padding: theme.insets.zero,
      style: ZamButtonStyle(radius: ios ? theme.radius.lg : theme.radius.pill),
      child: icon,
    );
  }
}
