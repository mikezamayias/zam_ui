part of '../components.dart';

// cupertino/nav_bar.dart _kNavBarEdgePadding: the bar's leading and trailing
// edge, and the large title's leading edge.
const double _kIosBarEdgePadding = 16;

// cupertino/nav_bar.dart: the back chevron's start padding, and the gap
// between the chevron and the back label.
const double _kIosBackStartPadding = 8;
const double _kIosBackLabelGap = 6;

// cupertino/nav_bar.dart _kNavBarBottomPadding under the large title.
const double _kIosLargeTitleBottomPadding = 8;

// material/app_bar.dart _kLeadingWidth: the square leading slot.
const double _kAndroidLeadingWidth = 56;

// widgets/navigation_toolbar.dart kMiddleSpacing: the title's start inset.
const double _kAndroidTitleSpacing = 16;

// The room after the trailing actions, so a 48 action button's icon sits 16
// from the edge, as Material 3 top app bar actions do.
const double _kAndroidTrailingPadding = 4;

/// The top of a screen: a platform top bar with back navigation and trailing
/// actions, and the screen title.
///
/// It follows the platform of the theme ([ZamThemeData.platform]):
///
/// * iOS: a [ZamPlatformMetrics.topBarHeight] bar with a back chevron and
///   [backLabel] at the leading edge and [trailing] at the trailing edge, and
///   the title below it as a leading-aligned large title in the room
///   [ZamPlatformMetrics.largeTitleTopBarHeight] leaves.
/// * Android: a Material 3 top app bar, [ZamPlatformMetrics.topBarHeight]
///   tall, with a back arrow at the leading edge, the title leading-aligned
///   in the title role and [trailing] at the trailing edge.
///
/// The bars grow rather than clip where large text needs more room.
class ZamScreenHeader extends StatelessWidget {
  /// Creates a [ZamScreenHeader].
  const ZamScreenHeader({
    required this.title,
    super.key,
    this.subtitle,
    this.onBack,
    this.trailing,
    this.padding,
    this.compact = false,
    this.backLabel = 'Back',
  });

  /// Main screen title text.
  final String title;

  /// Optional secondary subtitle text.
  final String? subtitle;

  /// Optional back button action callback.
  final VoidCallback? onBack;

  /// Optional trailing action widget.
  final Widget? trailing;

  /// Extra padding around the header.
  ///
  /// The header already keeps the platform's edge insets, so this defaults
  /// to none.
  final EdgeInsetsGeometry? padding;

  /// Whether to set the title in the title role instead of the large title
  /// under the iOS rules. The Android top app bar always uses the title role.
  final bool compact;

  /// The back control's semantic label, also shown next to the chevron under
  /// the iOS rules.
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final header = switch (context.zam.platform) {
      ZamPlatform.ios => _ios(context),
      ZamPlatform.android => _android(context),
    };
    return padding == null ? header : Padding(padding: padding!, child: header);
  }

  Widget _ios(BuildContext context) {
    final theme = context.zam;
    final metrics = theme.metrics;
    final palette = context.zamPalette;
    final typography = theme.typography;

    final back = onBack == null
        ? null
        : _BackControl(
            label: backLabel,
            onTap: onBack!,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  theme.icons.back,
                  size: metrics.topBarIconSize,
                  color: palette.primaryText,
                ),
                const SizedBox(width: _kIosBackLabelGap),
                Flexible(
                  child: Text(
                    backLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: typography.body(context, color: palette.primaryText),
                  ),
                ),
              ],
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ConstrainedBox(
          key: const ValueKey<String>('zam-screen-header-bar'),
          constraints: BoxConstraints(minHeight: metrics.topBarHeight),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: back == null ? _kIosBarEdgePadding : _kIosBackStartPadding,
              end: _kIosBarEdgePadding,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: back ?? const SizedBox.shrink(),
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
        ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: metrics.largeTitleTopBarHeight - metrics.topBarHeight,
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: _kIosBarEdgePadding,
              end: _kIosBarEdgePadding,
              bottom: _kIosLargeTitleBottomPadding,
            ),
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: _titleBlock(
                context,
                compact
                    ? typography.title(context)
                    : typography.largeTitle(context),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _android(BuildContext context) {
    final theme = context.zam;
    final metrics = theme.metrics;
    final palette = context.zamPalette;

    return ConstrainedBox(
      key: const ValueKey<String>('zam-screen-header-bar'),
      constraints: BoxConstraints(minHeight: metrics.topBarHeight),
      child: Row(
        children: [
          if (onBack == null)
            const SizedBox(width: _kAndroidTitleSpacing)
          else
            SizedBox(
              width: _kAndroidLeadingWidth,
              child: Center(
                child: _BackControl(
                  label: backLabel,
                  onTap: onBack!,
                  child: Icon(
                    theme.icons.back,
                    size: metrics.topBarIconSize,
                    color: palette.foreground,
                  ),
                ),
              ),
            ),
          if (onBack != null) const SizedBox(width: _kAndroidTitleSpacing),
          Expanded(
            child: _titleBlock(context, theme.typography.title(context)),
          ),
          if (trailing != null) ...[
            SizedBox(width: theme.spacing.sm),
            trailing!,
            const SizedBox(width: _kAndroidTrailingPadding),
          ] else
            const SizedBox(width: _kAndroidTitleSpacing),
        ],
      ),
    );
  }

  Widget _titleBlock(BuildContext context, TextStyle style) {
    final theme = context.zam;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: _ZamWholeWords(child: Text(title, style: style)),
        ),
        if (subtitle != null) ...[
          SizedBox(height: theme.spacing(0.5)),
          _ZamWholeWords(
            child: Text(subtitle!, style: theme.typography.subhead(context)),
          ),
        ],
      ],
    );
  }
}

/// The back control of [ZamScreenHeader]: a labeled button at least the
/// platform's minimum tap target in both directions.
class _BackControl extends StatelessWidget {
  const _BackControl({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final target = theme.metrics.minTapTarget;
    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: ZamPressable(
        onTap: onTap,
        radius: theme.platform == ZamPlatform.android
            ? theme.radius.pill
            : theme.radius.md,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: target, minHeight: target),
          child: Center(widthFactor: 1, child: child),
        ),
      ),
    );
  }
}
