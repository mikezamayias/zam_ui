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

// The room above the title and below the subtitle once they outgrow the 64
// bar. material/app_bar.dart _AppBarDefaultsM3 centers the titleLarge title
// (material/typography.dart, 22 x 1.27 = 28 tall) in its 64 toolbarHeight,
// which leaves (64 - 28) / 2 = 18 above and below it.
const double _kAndroidGrownBarPadding = 18;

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

    return _ZamTopBarBox(
      key: const ValueKey<String>('zam-screen-header-bar'),
      minHeight: metrics.topBarHeight,
      grownPadding: _kAndroidGrownBarPadding,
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

/// The Android bar of [ZamScreenHeader]: [minHeight] tall with [child]
/// centered while [child] fits, and [child] with [grownPadding] above and
/// below once it is taller, so a grown bar keeps the title off its edges.
class _ZamTopBarBox extends SingleChildRenderObjectWidget {
  const _ZamTopBarBox({
    required this.minHeight,
    required this.grownPadding,
    required Widget super.child,
    super.key,
  });

  final double minHeight;
  final double grownPadding;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _ZamRenderTopBarBox(minHeight, grownPadding);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _ZamRenderTopBarBox)
      ..minHeight = minHeight
      ..grownPadding = grownPadding;
  }
}

class _ZamRenderTopBarBox extends RenderShiftedBox {
  _ZamRenderTopBarBox(this._minHeight, this._grownPadding) : super(null);

  double get minHeight => _minHeight;
  double _minHeight;
  set minHeight(double value) {
    if (_minHeight == value) return;
    _minHeight = value;
    markNeedsLayout();
  }

  double get grownPadding => _grownPadding;
  double _grownPadding;
  set grownPadding(double value) {
    if (_grownPadding == value) return;
    _grownPadding = value;
    markNeedsLayout();
  }

  double _heightFor(double childHeight) =>
      childHeight <= _minHeight ? _minHeight : childHeight + 2 * _grownPadding;

  // The child takes any height up to the parent's, as the Row did inside
  // the 0.5.2 ConstrainedBox, and the padding only grows this box.
  BoxConstraints _childConstraints(BoxConstraints constraints) =>
      BoxConstraints(
        minWidth: constraints.minWidth,
        maxWidth: constraints.maxWidth,
        maxHeight: constraints.maxHeight,
      );

  Size _sizeFor(BoxConstraints constraints, Size childSize) => constraints
      .constrain(Size(childSize.width, _heightFor(childSize.height)));

  // The child sits centered, so it has the padding above and below once the
  // box has grown, and a parent that fixes the height keeps it centered.
  static double _childTop(Size size, Size childSize) =>
      math.max(0, (size.height - childSize.height) / 2);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _heightFor(child?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _heightFor(child?.getMaxIntrinsicHeight(width) ?? 0);

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _sizeFor(
    constraints,
    child?.getDryLayout(_childConstraints(constraints)) ?? Size.zero,
  );

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final child = this.child;
    if (child == null) return null;
    final childConstraints = _childConstraints(constraints);
    final result = child.getDryBaseline(childConstraints, baseline);
    if (result == null) return null;
    final childSize = child.getDryLayout(childConstraints);
    return result + _childTop(_sizeFor(constraints, childSize), childSize);
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(0, _minHeight));
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    size = _sizeFor(constraints, child.size);
    (child.parentData! as BoxParentData).offset = Offset(
      0,
      _childTop(size, child.size),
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
