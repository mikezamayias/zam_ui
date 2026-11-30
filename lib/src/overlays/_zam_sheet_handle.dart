part of '../overlays.dart';

/// The pill that marks a sheet as draggable.
///
/// Screen readers get a dismiss button, because they cannot drag. The pill
/// takes [ZamPlatformMetrics.sheetHandleSize]. Under the Android rules it is
/// centered in a 48 tall row, as the Material 3 drag handle is. Under the iOS
/// rules it sits 5 from the sheet edge in a 15 tall band, as the iOS grabber
/// does, and its 48 tall button reaches over the top of the content.
class _ZamSheetHandle extends StatelessWidget {
  const _ZamSheetHandle({
    required this.label,
    required this.onDismiss,
    required this.atTop,
  });

  final String label;
  final VoidCallback onDismiss;

  /// Whether the handle sits on the top edge of the sheet, as on a bottom
  /// sheet. A top sheet has it on the bottom edge.
  final bool atTop;

  // ponytail: the iOS grabber band, to move into ZamPlatformMetrics.
  // cupertino/sheet.dart dragHandleTopPadding 5, and dragHandlePadding 15
  // above the content.
  static const double _iosHandleInset = 5;
  static const double _iosHandleBand = 15;

  @override
  Widget build(BuildContext context) {
    final theme = context.zam;
    final palette = context.zamPalette;
    final size = theme.metrics.sheetHandleSize;
    final ios = theme.platform == ZamPlatform.ios;

    // The node covers the pill and a little room around it, not the whole
    // row. `container` keeps it from merging into the drag detector's node.
    // It is at least Android's 48px target, which also meets iOS's 44px.
    final target = theme.sizes.androidMinTapTarget;
    final pill = DecoratedBox(
      decoration: BoxDecoration(
        color: palette.mutedControl,
        borderRadius: theme.radius.pill,
      ),
      child: SizedBox.fromSize(size: size),
    );
    final button = Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onDismiss,
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: target, minHeight: target),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: theme.spacing(3)),
          child: ios
              ? Align(
                  alignment: atTop
                      ? Alignment.topCenter
                      : Alignment.bottomCenter,
                  widthFactor: 1,
                  child: Padding(
                    padding: atTop
                        ? const EdgeInsets.only(top: _iosHandleInset)
                        : const EdgeInsets.only(bottom: _iosHandleInset),
                    child: pill,
                  ),
                )
              : Center(widthFactor: 1, heightFactor: 1, child: pill),
        ),
      ),
    );

    if (!ios) return Center(child: button);
    // The band keeps the iOS spacing, and the button overflows it toward the
    // content. A pointer only reaches it inside the band, so the content
    // keeps its taps.
    return SizedBox(
      height: _iosHandleBand,
      child: OverflowBox(
        alignment: atTop ? Alignment.topCenter : Alignment.bottomCenter,
        minHeight: target,
        maxHeight: target,
        child: Center(child: button),
      ),
    );
  }
}
