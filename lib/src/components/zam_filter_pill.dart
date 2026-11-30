part of '../components.dart';

/// Filter pill button component supporting toggle selection states.
///
/// The pill is a capsule [ZamPlatformMetrics.compactButtonHeight] tall, 28
/// on iOS as a small capsule button and 32 on Android as an M3 filter chip,
/// inside a hit area of at least the platform's minimum tap target. An idle
/// pill has a hairline edge in the palette's `mutedControl` role, which keeps
/// a 3:1 boundary on the surfaces. A selected pill fills with the accent
/// control color, moved to reach 3:1 on the background and the card, so the
/// selection differs from an idle pill and the page by 3:1 (WCAG 1.4.11).
/// Its label uses the `label` role, in black or white on the selected fill.
/// At large text sizes the pill grows with its label.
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

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final palette = context.zamPalette;
    final radius = theme.radius.pill;
    final selectedFill = ZamOklchColor.withContrast(
      palette.primaryControl,
      surfaces: [palette.background, palette.card],
      minContrast: 3,
    );
    final edge = selected ? selectedFill : palette.mutedControl;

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
                color: selected ? selectedFill : theme.colors.transparent,
                borderRadius: radius,
                // Both the idle edge and the selected fill reach 3:1 on the
                // surfaces (WCAG 1.4.11).
                border: Border.fromBorderSide(theme.strokes.border(edge)),
              ),
              // The factors keep the pill at its content size above the
              // minimum, and centre the label in the room the minimum adds.
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Padding(
                  padding: theme.insets.symmetric(
                    horizontal: theme.metrics.compactButtonPadding,
                    vertical: theme.spacing.xs,
                  ),
                  child: Text(
                    label,
                    style: theme.typography.label(
                      context,
                      color: selected
                          ? ZamColorUtils.readableOn(selectedFill)
                          : palette.foreground,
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
