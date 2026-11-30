part of '../components.dart';

/// The content of a toast: a status icon, a title, an optional description
/// and an optional action at the trailing end.
///
/// It follows the platform rules of the theme ([ZamThemeData.platform]):
///
/// * iOS: a compact capsule, as wide as its content and centered, in the
///   style's tinted surface.
/// * Android: a Material 3 snack bar across the available width, one line
///   tall, or two with a description, in the style's inverse surface.
///
/// The text wraps and is never cut, so a long message reads in full.
class ZamToastContent extends StatelessWidget {
  /// Creates a [ZamToastContent] widget.
  const ZamToastContent({
    required this.style,
    required this.title,
    super.key,
    this.description,
    this.action,
  });

  /// Toast visual style configuration.
  final ZamToastStyle style;

  /// Main toast title.
  final String title;

  /// Optional toast description widget.
  final Widget? description;

  /// Optional action widget, such as a button, at the trailing end.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final ios = theme.platform == ZamPlatform.ios;

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _ZamWholeWords(
          child: Text(
            title,
            style: theme.typography.label(context, color: style.foreground),
          ),
        ),
        if (description != null) ...[
          SizedBox(height: theme.spacing(0.5)),
          DefaultTextStyle(
            style: ios
                ? theme.typography.footnote(
                    context,
                    color: style.subtleForeground,
                  )
                : theme.typography.subhead(
                    context,
                    color: style.subtleForeground,
                  ),
            // A Text description keeps its words whole too.
            child: _ZamWholeWords(child: description!),
          ),
        ],
      ],
    );

    final row = Row(
      mainAxisSize: ios ? MainAxisSize.min : MainAxisSize.max,
      children: [
        Icon(style.icon, size: theme.sizes.iconSm, color: style.iconForeground),
        SizedBox(width: ios ? theme.spacing.sm : theme.spacing(3)),
        if (ios) Flexible(child: text) else Expanded(child: text),
        if (action != null) ...[
          SizedBox(width: theme.spacing(3)),
          // The Android toast is an inverse surface, so its action draws
          // in the inverse roles.
          if (ios) action! else ZamInverseTheme(child: action!),
        ],
      ],
    );

    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color: style.background,
        // iOS rounds the short toast into a capsule. The M3 snack bar radius
        // is 4, and zam_ui keeps its own softer toast radius.
        borderRadius: ios
            ? theme.radius.circular(theme.radius.twentyFour)
            : theme.radius.toast,
        border: Border.fromBorderSide(theme.strokes.border(style.border)),
        boxShadow: [
          BoxShadow(
            color: style.shadowColor,
            blurRadius: theme.spacing.xl,
            offset: Offset(theme.spacing(0), theme.spacing(3)),
            spreadRadius: -theme.spacing.sm,
          ),
        ],
      ),
      child: Padding(
        // iOS: a capsule 40 tall for one line. Android:
        // material/snack_bar.dart pads the text 16 at the sides and 14 above
        // and below, so one line is 48 tall.
        padding: ios
            ? EdgeInsets.symmetric(
                horizontal: theme.spacing.md,
                vertical: theme.spacing(2.5),
              )
            : EdgeInsets.symmetric(
                horizontal: theme.spacing.md,
                vertical: theme.spacing(3.5),
              ),
        child: row,
      ),
    );

    return ios ? Center(child: surface) : surface;
  }
}
