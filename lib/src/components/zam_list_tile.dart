part of '../components.dart';

/// The spacing of a list row that differs between the platforms.
///
/// ponytail: these live here until they move into ZamPlatformMetrics.
enum _ZamListLayout {
  // cupertino/list_tile.dart, the notched (inset grouped) row:
  // _kNotchedPadding 14 on both sides, _kNotchedLeadingSize 30 and
  // _kNotchedLeadingToTitle 12. Together they put the text at 14 + 42, the
  // separator insets of cupertino/list_section.dart.
  ios(
    startPadding: 14,
    endPadding: 14,
    leadingWidth: 30,
    leadingGap: 12,
    trailingGap: 8,
  ),

  // material/list_tile.dart _LisTileDefaultsM3: contentPadding start 16 and
  // end 24, minLeadingWidth 24, and horizontalTitleGap 16 on both sides of
  // the title.
  android(
    startPadding: 16,
    endPadding: 24,
    leadingWidth: 24,
    leadingGap: 16,
    trailingGap: 16,
  );

  const _ZamListLayout({
    required this.startPadding,
    required this.endPadding,
    required this.leadingWidth,
    required this.leadingGap,
    required this.trailingGap,
  });

  static _ZamListLayout of(ZamPlatform platform) => switch (platform) {
    ZamPlatform.ios => ios,
    ZamPlatform.android => android,
  };

  final double startPadding;
  final double endPadding;
  final double leadingWidth;
  final double leadingGap;
  final double trailingGap;

  /// The size of an icon in the leading slot: 24 under M3
  /// (`material/list_tile.dart` leading icons), and 20 under iOS, which fits
  /// the 30 point leading box with room around the glyph.
  double iconSize(ZamThemeData theme) => switch (this) {
    ios => theme.sizes.iconLg,
    android => theme.sizes.iconXl,
  };
}

/// A list row with a leading slot, a title, a subtitle and a trailing slot.
///
/// It follows the platform rules of the theme ([ZamThemeData.platform]):
///
/// * iOS: a row of an inset grouped list, at least
///   [ZamPlatformMetrics.listRowHeight] tall, or
///   [ZamPlatformMetrics.listRowWithSubtitleHeight] with a subtitle. A row
///   with [onTap] and no [trailing] shows a chevron, because it opens
///   something.
/// * Android: a Material 3 list item, 56 tall or 72 with a subtitle, with the
///   M3 side padding and no chevron.
///
/// Put rows in a [ZamListGroup], which draws the surface and the separators.
/// A row outside a group can draw its own bottom divider with [showDivider]:
/// inset to the text on iOS and full width on Android.
class ZamListTile extends StatelessWidget {
  /// Creates a [ZamListTile].
  const ZamListTile({
    required this.title,
    super.key,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.semanticLabel,
    this.padding,
    this.showDivider = false,
    this.dense = false,
  }) : assert(
         onTap == null || semanticLabel != null,
         'Interactive ZamListTile instances must provide semanticLabel.',
       );

  /// Main title text.
  final String title;

  /// Optional subtitle text.
  final String? subtitle;

  /// Optional leading widget, such as an icon. An icon takes the platform's
  /// leading icon size.
  final Widget? leading;

  /// Optional trailing widget, such as a value or a control. Text in it is
  /// muted.
  final Widget? trailing;

  /// Tap callback for interactive tiles.
  final VoidCallback? onTap;

  /// Accessibility semantic label.
  final String? semanticLabel;

  /// Custom padding, in place of the platform's row padding.
  final EdgeInsetsGeometry? padding;

  /// Whether to display a bottom divider. Leave it off inside a
  /// [ZamListGroup], which draws its own separators.
  final bool showDivider;

  /// Whether to render with less vertical padding, down to the minimum tap
  /// target height.
  final bool dense;

  EdgeInsetsGeometry _padding(ZamThemeData theme) {
    if (padding case final padding?) return padding;
    final layout = _ZamListLayout.of(theme.platform);
    final vertical = dense ? theme.spacing.xs : theme.spacing.sm;
    return EdgeInsetsDirectional.fromSTEB(
      layout.startPadding,
      vertical,
      layout.endPadding,
      vertical,
    );
  }

  /// Where a separator below this row starts: at the text on iOS, and at the
  /// edge on Android.
  double _separatorIndent(ZamThemeData theme, TextDirection direction) {
    if (theme.platform == ZamPlatform.android) return 0;
    final layout = _ZamListLayout.of(theme.platform);
    final resolved = _padding(theme).resolve(direction);
    final start = direction == TextDirection.rtl
        ? resolved.right
        : resolved.left;
    return start +
        (leading != null ? layout.leadingWidth + layout.leadingGap : 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final metrics = theme.metrics;
    final scheme = ShadTheme.of(context).colorScheme;
    final layout = _ZamListLayout.of(theme.platform);
    final ios = theme.platform == ZamPlatform.ios;
    final minHeight = dense
        ? metrics.minTapTarget
        : subtitle == null
        ? metrics.listRowHeight
        : metrics.listRowWithSubtitleHeight;
    final bodyStyle = theme.typography.body(context);

    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight),
      child: Padding(
        padding: _padding(theme),
        child: Row(
          children: [
            if (leading != null) ...[
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: layout.leadingWidth),
                child: Center(
                  widthFactor: 1,
                  child: IconTheme.merge(
                    data: IconThemeData(size: layout.iconSize(theme)),
                    child: leading!,
                  ),
                ),
              ),
              SizedBox(width: layout.leadingGap),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: bodyStyle),
                  if (subtitle != null) ...[
                    SizedBox(height: theme.spacing(0.5)),
                    Text(
                      subtitle!,
                      style: theme.typography.subhead(
                        context,
                        color: scheme.mutedForeground,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: layout.trailingGap),
              DefaultTextStyle.merge(
                // iOS shows a trailing value in the body size, M3 one size
                // down. Both mute it.
                style: (ios ? bodyStyle : theme.typography.subhead(context))
                    .copyWith(color: scheme.mutedForeground),
                child: IconTheme.merge(
                  data: IconThemeData(color: scheme.mutedForeground),
                  child: trailing!,
                ),
              ),
            ] else if (onTap != null && ios) ...[
              SizedBox(width: layout.trailingGap),
              // cupertino/list_tile.dart CupertinoListTileChevron: the
              // chevron is as large as the body text.
              Icon(
                theme.icons.chevronRight,
                size: bodyStyle.fontSize,
                color: scheme.mutedForeground,
              ),
            ],
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onTap != null)
          Semantics(
            button: true,
            label: semanticLabel,
            onTap: onTap,
            child: ZamPressable(
              onTap: onTap,
              radius: theme.radius.zero,
              child: content,
            ),
          )
        else
          content,
        if (showDivider)
          ZamDivider(
            indent: _separatorIndent(theme, Directionality.of(context)),
          ),
      ],
    );
  }
}
