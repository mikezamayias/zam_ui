part of '../components.dart';

/// A text action for the actions of a [ZamDialog].
///
/// It follows the platform rules of the theme ([ZamThemeData.platform]):
///
/// * iOS: an alert button that fills its cell, at least
///   [ZamPlatformMetrics.dialogActionHeight] tall, with a centered label in
///   the body size. [isDefault] sets the label in SemiBold.
/// * Android: a Material 3 text button,
///   [ZamPlatformMetrics.dialogActionHeight] tall inside a
///   [ZamPlatformMetrics.minTapTarget] hit area, with a SemiBold label.
///
/// The label takes the accent color, or the destructive color when
/// [destructive] is set. At large text sizes it follows the system text size
/// only as far as its widest word fits, never below the default size. Under
/// the iOS rules the actions stack first when a label at the system text
/// size does not fit half the row.
class ZamDialogAction extends StatelessWidget {
  /// Creates a [ZamDialogAction].
  const ZamDialogAction({
    required this.label,
    required this.onPressed,
    super.key,
    this.isDefault = false,
    this.destructive = false,
  });

  /// The action label, also read by screen readers.
  final String label;

  /// Called when the action is pressed. Null disables the action.
  final VoidCallback? onPressed;

  /// Whether this is the action that Return would choose, which iOS sets in
  /// SemiBold.
  final bool isDefault;

  /// Whether the action destroys data.
  final bool destructive;

  // Horizontal label padding. Only the dialog action uses it.
  // iOS: cupertino/dialog.dart pads an action label 8 on each side.
  // Android: material/text_button.dart _TextButtonDefaultsM3 padding 12.
  static double _labelPadding(ZamPlatform platform) => switch (platform) {
    ZamPlatform.ios => 8,
    ZamPlatform.android => 12,
  };

  /// The label style of an action on [platform].
  static TextStyle _style(
    BuildContext context, {
    required bool isDefault,
    required bool destructive,
  }) {
    final theme = context.zam;
    final palette = context.zamPalette;
    final color = destructive ? palette.destructiveText : palette.primaryText;
    return switch (theme.platform) {
      ZamPlatform.ios =>
        theme.typography
            .body(context, color: color)
            .copyWith(
              fontWeight: isDefault
                  ? ZamTypographyTokens.semibold
                  : ZamTypographyTokens.regular,
            ),
      ZamPlatform.android => theme.typography.label(context, color: color),
    };
  }

  /// The width this action's label needs on one line, padding included.
  double _intrinsicWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: _style(
          context,
          isDefault: isDefault,
          destructive: destructive,
        ),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width + 2 * _labelPadding(context.zam.platform);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final metrics = theme.metrics;
    final enabled = onPressed != null;
    // At large text sizes the label keeps its words whole, as the dialog's
    // title and message do.
    final text = _ZamWholeWords(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: _style(context, isDefault: isDefault, destructive: destructive),
      ),
    );
    final padded = ConstrainedBox(
      constraints: BoxConstraints(minHeight: metrics.dialogActionHeight),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _labelPadding(theme.platform),
          vertical: theme.spacing.sm,
        ),
        child: Center(widthFactor: 1, child: text),
      ),
    );

    final action = switch (theme.platform) {
      // The cell is the button, so the press feedback fills it.
      ZamPlatform.ios => ZamPressable(
        onTap: onPressed,
        enabled: enabled,
        radius: theme.radius.zero,
        child: padded,
      ),
      // The 40 tall button sits in a 48 tall hit area, as M3 pads a text
      // button to its tap target. The outer detector takes the taps that land
      // beside the button.
      ZamPlatform.android => GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: metrics.minTapTarget,
            minHeight: metrics.minTapTarget,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: ZamPressable(
              onTap: onPressed,
              enabled: enabled,
              radius: theme.radius.md,
              child: padded,
            ),
          ),
        ),
      ),
    };

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : theme.opacities.disabled,
        child: action,
      ),
    );
  }
}
