part of '../components.dart';

/// An alert dialog with a title, a message and actions, with static helpers
/// for a message and a confirmation.
///
/// Show it with [showZamDialog]. It sits on a [ZamDialogSurface] and follows
/// the platform rules of the theme ([ZamThemeData.platform]):
///
/// * iOS: an alert, [ZamPlatformMetrics.dialogMaxWidth] wide, with a centered
///   title and message. Two actions share a row split by a hairline, and more
///   actions, or labels that do not fit half the width, stack.
/// * Android: a Material 3 dialog, with a leading-aligned title and message
///   and the actions at the trailing edge. With an [icon], the icon and the
///   title are centered and the message stays leading-aligned. The actions
///   wrap below one another when they do not fit on one line.
///
/// List [actions] with the cancel or dismissive action first. It then sits on
/// the leading side of a row, and at the bottom of an iOS stack. Use
/// [ZamDialogAction]s, so that the actions take the platform's form. Neither
/// platform shows a close button on an alert, so the dialog has none.
///
/// The title and message scroll when they are taller than the screen allows,
/// and the actions stay in view.
class ZamDialog extends StatelessWidget {
  /// Creates a [ZamDialog].
  const ZamDialog({
    required this.title,
    required this.message,
    super.key,
    this.icon,
    this.destructive = false,
    this.actions = const [],
  });

  /// Dialog title text.
  final String title;

  /// Dialog description message text.
  final String message;

  /// Optional icon above the title.
  final IconData? icon;

  /// Whether the dialog represents a destructive confirmation, which tints
  /// the icon with the destructive color.
  final bool destructive;

  /// The actions, cancel first, usually [ZamDialogAction]s.
  final List<Widget> actions;

  /// Displays an informational alert dialog with an OK confirmation button.
  static Future<void> showMessage({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'OK',
  }) {
    return showZamDialog<void>(
      context: context,
      builder: (dialogContext) => ZamDialog(
        title: title,
        message: message,
        actions: [
          ZamDialogAction(
            label: confirmText,
            isDefault: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  /// Displays a boolean confirmation dialog returning `true` if confirmed or `false` if cancelled.
  static Future<bool> showConfirmation({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    IconData? icon,
    bool destructive = false,
  }) async {
    final result = await showZamDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => ZamDialog(
        title: title,
        message: message,
        icon: icon,
        destructive: destructive,
        actions: [
          ZamDialogAction(
            label: cancelText,
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
          ZamDialogAction(
            label: confirmText,
            // HIG: a destructive action is never the default one.
            isDefault: !destructive,
            destructive: destructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final palette = context.zamPalette;
    final ios = theme.platform == ZamPlatform.ios;
    final pad = theme.metrics.dialogPadding;
    // iOS centers the whole alert. M3 centers the icon and the title under
    // it, and keeps the supporting text at the leading edge.
    final titleAlign = ios || icon != null ? TextAlign.center : TextAlign.start;
    final messageAlign = ios ? TextAlign.center : TextAlign.start;

    final header = Column(
      mainAxisSize: MainAxisSize.min,
      // On Android each line spans the width, so its alignment decides where
      // its text sits.
      crossAxisAlignment: ios
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.stretch,
      children: [
        if (icon != null) ...[
          Center(
            child: _ZamDialogIcon(icon: icon!, destructive: destructive),
          ),
          SizedBox(height: ios ? theme.spacing(3) : theme.spacing.md),
        ],
        Semantics(
          header: true,
          child: _ZamWholeWords(
            child: Text(
              title,
              textAlign: titleAlign,
              style: ios
                  ? theme.typography.headline(context)
                  : theme.typography.title(context),
            ),
          ),
        ),
        // cupertino/dialog.dart leaves 2 between the title and the message,
        // and material/dialog.dart 16.
        SizedBox(height: ios ? theme.spacing(0.5) : theme.spacing.md),
        _ZamWholeWords(
          child: Text(
            message,
            textAlign: messageAlign,
            style: ios
                ? theme.typography.footnote(
                    context,
                    color: palette.cardForeground,
                  )
                : theme.typography.body(
                    context,
                    color: palette.mutedForeground,
                  ),
          ),
        ),
      ],
    );

    // iOS pads the text alone and draws the actions edge to edge below a
    // hairline. M3 pads the dialog and leaves the padding between the text
    // and the actions.
    final text = Padding(
      padding: ios
          ? EdgeInsets.all(pad)
          : EdgeInsets.fromLTRB(pad, pad, pad, actions.isEmpty ? pad : 0),
      child: SizedBox(width: double.infinity, child: header),
    );
    final footer = actions.isEmpty
        ? null
        : ios
        ? _ZamAlertActions(actions: actions)
        : Padding(
            padding: EdgeInsets.fromLTRB(pad, pad, pad, pad),
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: theme.spacing.sm,
              children: actions,
            ),
          );

    return Semantics(
      namesRoute: true,
      label: title,
      role: SemanticsRole.dialog,
      child: ZamDialogSurface(
        child: LayoutBuilder(
          builder: (context, box) {
            if (footer == null) return SingleChildScrollView(child: text);
            // Without a height limit, such as in a scroll view, nothing needs
            // to scroll.
            if (!box.hasBoundedHeight) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [text, footer],
              );
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: SingleChildScrollView(child: text)),
                footer,
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The actions of an iOS alert: one row of two cells split by a hairline, or
/// a stack with the first action at the bottom.
class _ZamAlertActions extends StatelessWidget {
  const _ZamAlertActions({required this.actions});

  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final hairline = context.zam.strokes.hairline;
        final cell = (box.maxWidth - hairline) / 2;
        // Only a ZamDialogAction can tell how wide its label is. Any other
        // widget is assumed to fit.
        final fits =
            actions.length == 2 &&
            actions.every(
              (action) =>
                  action is! ZamDialogAction ||
                  action._intrinsicWidth(context) <= cell,
            );

        final Widget body;
        if (actions.length == 1) {
          body = actions.single;
        } else if (fits) {
          body = IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: actions.first),
                const ZamDivider.vertical(),
                Expanded(child: actions.last),
              ],
            ),
          );
        } else {
          final stacked = actions.reversed.toList();
          body = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, action) in stacked.indexed) ...[
                if (index > 0) const ZamDivider(),
                action,
              ],
            ],
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [const ZamDivider(), body],
        );
      },
    );
  }
}

/// The icon tile above a dialog title.
class _ZamDialogIcon extends StatelessWidget {
  const _ZamDialogIcon({required this.icon, required this.destructive});

  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final palette = context.zamPalette;
    final tint = destructive ? palette.destructive : palette.primary;

    return Container(
      width: theme.spacing.xl,
      height: theme.spacing.xl,
      decoration: BoxDecoration(
        color: theme.opacities.apply(tint, theme.opacities.subtleTint),
        borderRadius: theme.radius.circular(theme.radius.ten),
      ),
      child: Icon(
        icon,
        size: theme.sizes.iconSm,
        color: destructive ? palette.destructiveText : palette.primaryText,
      ),
    );
  }
}
