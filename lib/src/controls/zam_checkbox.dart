part of '../controls.dart';

/// A checkbox that draws a box and a check mark.
///
/// It draws through shad's checkbox. The theme maps the palette onto it: the
/// checked fill is `primaryControl`, the checked edge follows `primaryText`
/// when the theme sets that role, and the unchecked edge is `mutedControl`. [color], [borderColor] and [checkedBorderColor]
/// override those per instance.
///
/// The box keeps `zam_ui`'s rounded square on both platforms, and its size
/// and feedback follow the theme's platform:
///
/// * iOS: a 22 box, the size of the iOS check symbols beside body text,
///   whose content dims while pressed.
/// * Android: an 18 box, as an M3 checkbox, centred in a 40 circular state
///   layer.
///
/// Both sit in a hit area of at least the platform's minimum tap target, 44
/// or 48. [size] overrides the box size inside its 1 pixel edge. The
/// checkbox reports the checked state and the tap action. Without a
/// [semanticLabel] those merge into the nearest labelled ancestor.
class ZamCheckbox extends StatelessWidget {
  /// Creates a [ZamCheckbox].
  const ZamCheckbox({
    required this.value,
    super.key,
    this.onChanged,
    this.enabled = true,
    this.size,
    this.color,
    this.borderColor,
    this.checkedBorderColor,
    this.focusNode,
    this.semanticLabel,
  });

  /// Whether the box is checked.
  final bool value;

  /// Called with the new value on a tap, on Enter and on Space.
  ///
  /// A null callback disables the checkbox.
  final ValueChanged<bool>? onChanged;

  /// Whether the checkbox reacts to input.
  final bool enabled;

  /// Width and height of the box.
  final double? size;

  /// Fill of the checked box.
  final Color? color;

  /// Color of the box edge, or the palette's `mutedControl` while unchecked
  /// and the theme's edge while checked when null.
  final Color? borderColor;

  /// Color of the box edge while checked, or [borderColor] when null.
  final Color? checkedBorderColor;

  /// Focus node for keyboard focus, or null to let the widget own one.
  final FocusNode? focusNode;

  /// Accessible name of the checkbox.
  final String? semanticLabel;

  // iOS: the SF Symbols checkmark.circle at the 17 point body size draws
  // about 22 points. No Cupertino constant.
  // Android: material/checkbox.dart Checkbox.width 18, and
  // material/constants.dart kRadialReactionRadius 20, a 40 state layer.
  // ponytail: these move into ZamPlatformMetrics as checkboxSize and
  // stateLayerSize.
  static double _boxSize(ZamPlatform platform) => switch (platform) {
    ZamPlatform.ios => 22,
    ZamPlatform.android => 18,
  };
  static const double _androidStateLayer = 40;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final interactive = enabled && onChanged != null;
    // An unchecked box edges in `mutedControl`, which reaches 3:1 on the
    // surfaces, where shad's `input` edge does not.
    final edge = value
        ? (checkedBorderColor ?? borderColor)
        : (borderColor ?? context.zamPalette.mutedControl);
    final android = theme.platform == ZamPlatform.android;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    void toggle() => onChanged!(!value);

    // ZamPressable owns the tap, the keyboard, the focus ring and the press
    // feedback. shad's box only draws.
    Widget box = IgnorePointer(
      child: ExcludeFocus(
        child: ShadCheckbox(
          value: value,
          enabled: interactive,
          // shad draws its 1 pixel edge outside the size it is given, so the
          // platform box with its edge is the platform size.
          size: size ?? _boxSize(theme.platform) - 2,
          checkboxPadding: theme.insets.zero,
          color: color,
          duration: reduceMotion ? Duration.zero : null,
          decoration: edge == null
              ? null
              : ShadDecoration(border: ShadBorder.all(color: edge)),
        ),
      ),
    );
    if (android) {
      box = SizedBox.square(
        dimension: _androidStateLayer,
        child: Center(child: box),
      );
    }

    return Semantics(
      checked: value,
      label: semanticLabel,
      enabled: interactive,
      focusable: interactive,
      onTap: interactive ? toggle : null,
      child: ExcludeSemantics(
        child: ZamTapTarget(
          child: ZamPressable(
            onTap: interactive ? toggle : null,
            enabled: interactive,
            focusNode: focusNode,
            radius: android ? theme.radius.pill : theme.radius.sm,
            child: box,
          ),
        ),
      ),
    );
  }
}
