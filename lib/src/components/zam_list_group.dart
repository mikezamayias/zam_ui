part of '../components.dart';

/// A group of list rows on one rounded surface, with a hairline between rows.
///
/// The group draws the surface of a [ZamSurface] and clips the rows to its
/// corners, so a row's press feedback stops at them. It follows the platform
/// rules of the theme ([ZamThemeData.platform]):
///
/// * iOS: an inset grouped list. Each separator starts at the text of the
///   row above it, past its leading slot.
/// * Android: the rows keep their Material 3 sizes, and the separators run
///   the full width of the surface.
///
/// [children] are usually [ZamListTile]s without `showDivider`. Any other
/// widget gets a separator at the platform's row padding.
class ZamListGroup extends StatelessWidget {
  /// Creates a [ZamListGroup] around [children].
  const ZamListGroup({required this.children, super.key});

  /// The rows, from top to bottom.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final direction = Directionality.of(context);
    final radius = theme.radius.xl;

    double indentAbove(Widget row) => switch (row) {
      ZamListTile() => row._separatorIndent(theme, direction),
      _ when theme.platform == ZamPlatform.ios =>
        theme.metrics.listRowPadding.start,
      _ => 0,
    };

    return ZamSurface(
      padding: theme.insets.zero,
      radius: radius,
      child: ClipRRect(
        // The surface border sits inside the corners, one hairline in.
        borderRadius: radius - BorderRadius.circular(theme.strokes.hairline),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, child) in children.indexed) ...[
              if (index > 0)
                ZamDivider(indent: indentAbove(children[index - 1])),
              child,
            ],
          ],
        ),
      ),
    );
  }
}
