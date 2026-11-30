part of '../components.dart';

/// Primary button component supporting multiple variants, sizes, loading
/// states, and leading/trailing slots.
///
/// The variants and colors are `zam_ui`'s own on every platform. The frame
/// follows the theme's platform ([ZamThemeData.platform]):
///
/// * iOS: [ZamButtonSize.small] is 28 tall and a capsule, as a small
///   `CupertinoButton`. [ZamButtonSize.medium] is 44 tall and
///   [ZamButtonSize.large] 50 tall, both rounded rectangles on the theme's
///   large radius, as a large `CupertinoButton`.
/// * Android: [ZamButtonSize.small] is 32, [ZamButtonSize.medium] the M3
///   common button height of 40, and [ZamButtonSize.large] 56, all with the
///   full stadium shape.
///
/// A button shorter than the platform's minimum tap target keeps a hit area
/// of that size around it. Labels use the `label` role, and the large size
/// uses `headline`. Press feedback comes from [ZamPressable]: the content
/// dims on iOS and a state layer covers the button on Android.
class ZamButton extends StatefulWidget {
  /// Creates a standard [ZamButton].
  const ZamButton({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.variant = ZamButtonVariant.primary,
    this.size = ZamButtonSize.medium,
    this.leading,
    this.trailing,
    this.isExpanded = false,
    this.isLoading = false,
    this.enabled,
    this.width,
    this.height,
    this.padding,
    this.style,
  }) : assert(
         label != null || child != null,
         'ZamButton requires either label or child.',
       );

  /// Creates an outlined variant [ZamButton].
  const ZamButton.outline({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.size = ZamButtonSize.medium,
    this.leading,
    this.trailing,
    this.isExpanded = false,
    this.isLoading = false,
    this.enabled,
    this.width,
    this.height,
    this.padding,
    this.style,
  }) : assert(
         label != null || child != null,
         'ZamButton.outline requires either label or child.',
       ),
       variant = ZamButtonVariant.outline;

  /// Creates a destructive variant [ZamButton].
  const ZamButton.destructive({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.size = ZamButtonSize.medium,
    this.leading,
    this.trailing,
    this.isExpanded = false,
    this.isLoading = false,
    this.enabled,
    this.width,
    this.height,
    this.padding,
    this.style,
  }) : assert(
         label != null || child != null,
         'ZamButton.destructive requires either label or child.',
       ),
       variant = ZamButtonVariant.destructive;

  /// Creates a link variant [ZamButton].
  const ZamButton.link({
    super.key,
    this.label,
    this.child,
    this.onPressed,
    this.size = ZamButtonSize.medium,
    this.leading,
    this.trailing,
    this.isExpanded = false,
    this.isLoading = false,
    this.enabled,
    this.width,
    this.height,
    this.padding,
    this.style,
  }) : assert(
         label != null || child != null,
         'ZamButton.link requires either label or child.',
       ),
       variant = ZamButtonVariant.link;

  /// Button text label.
  final String? label;

  /// Custom child widget.
  final Widget? child;

  /// Callback executed when the button is pressed.
  final VoidCallback? onPressed;

  /// Visual variant style.
  final ZamButtonVariant variant;

  /// Size configuration.
  final ZamButtonSize size;

  /// Optional leading widget (icon/avatar).
  final Widget? leading;

  /// Optional trailing widget.
  final Widget? trailing;

  /// Whether the button should expand to fill horizontal width.
  final bool isExpanded;

  /// Whether to display a loading indicator.
  final bool isLoading;

  /// Explicit enable/disable state override.
  final bool? enabled;

  /// Custom width.
  final double? width;

  /// Custom height.
  final double? height;

  /// Custom padding.
  final EdgeInsetsGeometry? padding;

  /// Style overrides; null keeps the variant's theme look.
  final ZamButtonStyle? style;

  @override
  State<ZamButton> createState() => _ZamButtonState();
}

// The frame of each size per platform: height, side padding and radius. A
// null radius is the full stadium. Sources, in the Flutter 3.50 SDK at
// packages/flutter/lib/src:
// * iOS small: cupertino/constants.dart kCupertinoButtonMinSize small 28,
//   kCupertinoButtonPadding small 12, kCupertinoButtonSizeBorderRadius small
//   40, a capsule.
// * iOS medium: the same tables for large: 44, padding 20, radius 12.
// * iOS large: 50, the full-width iOS call to action. No Cupertino constant.
// * Android small: material/chip.dart _kChipHeight 32, with the 16 side
//   padding of a chip (8 padding and 8 label padding).
// * Android medium: material/filled_button.dart minimumSize 40, padding 24,
//   StadiumBorder.
// * Android large: material/floating_action_button.dart extended height 56,
//   the M3 height of a large call to action, padding 24.
// The small side padding is ZamPlatformMetrics.compactButtonPadding, shared
// with ZamFilterPill. The rest only the button uses.
({double height, double padding, BorderRadius? radius}) _zamButtonFrame(
  ZamThemeData theme,
  ZamButtonSize size,
) {
  final metrics = theme.metrics;
  final ios = theme.platform == ZamPlatform.ios;
  return switch (size) {
    ZamButtonSize.small ||
    // Deprecated alias, kept until 1.0.
    // ignore: deprecated_member_use_from_same_package
    ZamButtonSize.sm => (
      height: metrics.compactButtonHeight,
      padding: metrics.compactButtonPadding,
      radius: null,
    ),
    ZamButtonSize.medium ||
    // Deprecated alias, kept until 1.0.
    // ignore: deprecated_member_use_from_same_package
    ZamButtonSize.regular => (
      height: metrics.buttonHeight,
      padding: ios ? 20 : 24,
      radius: ios ? theme.radius.lg : null,
    ),
    ZamButtonSize.large ||
    // Deprecated alias, kept until 1.0.
    // ignore: deprecated_member_use_from_same_package
    ZamButtonSize.lg => (
      height: ios ? 50 : 56,
      padding: ios ? 20 : 24,
      radius: ios ? theme.radius.lg : null,
    ),
  };
}

class _ZamButtonState extends State<ZamButton> {
  // Tracked only to draw ZamButtonStyle.pressedBackgroundColor. The press
  // feedback itself is ZamPressable's.
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final widget = this.widget;
    final label = widget.label;
    final onPressed = widget.onPressed;
    final variant = widget.variant;
    final isLoading = widget.isLoading;
    final theme = context.zam;
    final hasAction = onPressed != null;
    final effectiveEnabled =
        (widget.enabled ?? hasAction) && hasAction && !isLoading;
    final effectiveLabel = label ?? '';
    final shadVariant = switch (variant) {
      ZamButtonVariant.primary => ShadButtonVariant.primary,
      ZamButtonVariant.secondary => ShadButtonVariant.secondary,
      ZamButtonVariant.outline => ShadButtonVariant.outline,
      ZamButtonVariant.ghost => ShadButtonVariant.ghost,
      ZamButtonVariant.destructive => ShadButtonVariant.destructive,
      ZamButtonVariant.link => ShadButtonVariant.link,
    };
    final frame = _zamButtonFrame(theme, widget.size);
    final isLarge = frame.height > theme.metrics.buttonHeight;

    final overrides = widget.style ?? const ZamButtonStyle();
    final shadTheme = ShadTheme.of(context);
    final buttonTheme = switch (variant) {
      ZamButtonVariant.primary => shadTheme.primaryButtonTheme,
      ZamButtonVariant.secondary => shadTheme.secondaryButtonTheme,
      ZamButtonVariant.outline => shadTheme.outlineButtonTheme,
      ZamButtonVariant.ghost => shadTheme.ghostButtonTheme,
      ZamButtonVariant.destructive => shadTheme.destructiveButtonTheme,
      ZamButtonVariant.link => shadTheme.linkButtonTheme,
    };

    // A debug hint that does not stop the build, so debug and release draw
    // the same fallback: the 50% fade with ShadButton's disabled node.
    if (kDebugMode && label == null && overrides.hasDisabledColors) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: FlutterError(
            'ZamButton needs a label to draw disabled colors, so a screen '
            'reader hears it as disabled. Without one it fades to 50% '
            'instead.',
          ),
          library: 'zam_ui',
        ),
      );
    }

    // With disabled colors, a disabled or loading labeled button keeps
    // ShadButton enabled so it skips the 50% fade. Loading keeps the default
    // colors.
    final keepsFullOpacity =
        label != null && !effectiveEnabled && overrides.hasDisabledColors;
    final drawsDisabledColors = keepsFullOpacity && !isLoading;
    final foreground = drawsDisabledColors
        ? overrides.disabledForegroundColor ?? overrides.foregroundColor
        : overrides.foregroundColor;
    final overridesColors =
        overrides.backgroundColor != null || foreground != null;
    final restingFill =
        (drawsDisabledColors
            ? overrides.disabledBackgroundColor ?? overrides.backgroundColor
            : overrides.backgroundColor) ??
        (overridesColors
            ? buttonTheme.backgroundColor ?? theme.colors.transparent
            : null);
    final pressedFill = drawsDisabledColors
        ? null
        : overrides.pressedBackgroundColor;
    final fill = _pressed && effectiveEnabled && pressedFill != null
        ? pressedFill
        : restingFill;
    final roleStyle = isLarge
        ? theme.typography.headline(context)
        : theme.typography.label(context);
    final textStyle = (buttonTheme.textStyle ?? shadTheme.textTheme.small)
        .merge(roleStyle)
        .merge(overrides.textStyle);
    final radius = overrides.radius ?? frame.radius ?? theme.radius.pill;

    // ShadButton only draws: ZamPressable owns the tap, the keyboard, the
    // focus ring and the press feedback, so shad's hover fill, pressed fill
    // and one pixel press nudge never show.
    final button = ZamTapTarget(
      child: Listener(
        onPointerDown: (_) => _setPressed(true),
        onPointerUp: (_) => _setPressed(false),
        onPointerCancel: (_) => _setPressed(false),
        child: ZamPressable(
          onTap: effectiveEnabled ? onPressed : null,
          enabled: effectiveEnabled,
          radius: radius,
          // The platform height is a minimum outside shad's border, so an
          // outline button is as tall as a filled one, and large text grows
          // the button instead of clipping.
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: widget.height ?? frame.height,
            ),
            child: IgnorePointer(
              child: ShadButton.raw(
                variant: shadVariant,
                enabled: effectiveEnabled || keepsFullOpacity,
                canRequestFocus: false,
                onPressed: effectiveEnabled ? onPressed : null,
                leading: isLoading ? const _ZamLoadingDot() : widget.leading,
                trailing: widget.trailing,
                width: widget.isExpanded ? double.infinity : widget.width,
                height: 0,
                padding:
                    widget.padding ??
                    theme.insets.symmetric(horizontal: frame.padding),
                gap: theme.spacing.sm,
                pressedOffset: Offset.zero,
                backgroundColor: fill,
                hoverBackgroundColor: fill,
                pressedBackgroundColor: fill,
                foregroundColor: foreground,
                hoverForegroundColor: foreground,
                pressedForegroundColor: foreground,
                textStyle: textStyle,
                decoration: ShadDecoration(border: ShadBorder(radius: radius)),
                // A label wraps by words when the button's width is known.
                // A content-width button gets unbounded width from shad's row,
                // where a flexible label cannot lay out, so it stays on one
                // line.
                // ponytail: a content-width label that outgrows its row still
                // overflows; a render object that wraps under a bounded parent
                // would lift that.
                child:
                    widget.child ??
                    (widget.isExpanded || widget.width != null
                        ? Flexible(
                            child: Text(
                              effectiveLabel,
                              textAlign: TextAlign.center,
                            ),
                          )
                        : Text(effectiveLabel)),
              ),
            ),
          ),
        ),
      ),
    );

    // One node for the button. With a label it replaces everything below,
    // so a screen reader finds one stop and a disabled label never merges
    // upward. Without one, the child's text merges into it.
    final node = Semantics(
      container: label != null,
      button: true,
      enabled: effectiveEnabled,
      focusable: effectiveEnabled,
      label: label,
      onTap: effectiveEnabled ? onPressed : null,
      excludeSemantics: label != null,
      child: button,
    );
    return label == null ? MergeSemantics(child: node) : node;
  }
}
