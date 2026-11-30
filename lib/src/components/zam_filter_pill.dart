part of '../components.dart';

/// Filter pill button component supporting toggle selection states.
///
/// The pill is a capsule [ZamPlatformMetrics.compactButtonHeight] tall, 28
/// on iOS as a small capsule button and 32 on Android as an M3 filter chip,
/// inside a hit area of at least the platform's minimum tap target. Its
/// label uses the `label` role. At large text sizes the pill grows with its
/// label.
class ZamFilterPill extends StatelessWidget {
  /// Creates a [ZamFilterPill].
  const ZamFilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  /// Filter pill label text.
  final String label;

  /// Whether the pill is selected.
  final bool selected;

  /// Tap selection callback.
  final VoidCallback onTap;

  // Side padding: cupertino/constants.dart kCupertinoButtonPadding small 12,
  // and material/filter_chip.dart padding 8 plus labelPadding 8 on Android.
  // ponytail: moves into ZamPlatformMetrics as compactButtonPadding.
  static double _sidePadding(ZamPlatform platform) => switch (platform) {
    ZamPlatform.ios => 12,
    ZamPlatform.android => 16,
  };

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final scheme = ShadTheme.of(context).colorScheme;
    final radius = theme.radius.pill;

    return Semantics(
      container: true,
      button: true,
      focusable: true,
      selected: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: ZamTapTarget(
        child: ZamPressable(
          onTap: onTap,
          radius: radius,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: theme.metrics.compactButtonHeight,
              minWidth: theme.metrics.compactButtonHeight,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: selected ? scheme.secondary : theme.colors.transparent,
                borderRadius: radius,
                border: Border.fromBorderSide(
                  theme.strokes.border(scheme.border),
                ),
              ),
              // The factors keep the pill at its content size above the
              // minimum, and centre the label in the room the minimum adds.
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Padding(
                  padding: theme.insets.symmetric(
                    horizontal: _sidePadding(theme.platform),
                    vertical: theme.spacing.xs,
                  ),
                  child: Text(
                    label,
                    style: theme.typography.label(
                      context,
                      color: scheme.foreground,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
