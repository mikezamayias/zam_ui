part of '../shell.dart';

/// A screen frame: a background, a body and an optional bar at the bottom.
///
/// It does what apps use from Material's `Scaffold` without a Material
/// ancestor:
///
/// * It fills its box with [backgroundColor].
/// * It places [bottomBar] at the bottom at its own height. The bar's
///   [MediaQuery] keeps the bottom padding and has the top padding removed.
///   Under the Android rules of [ZamPlatform] the body gets the box above
///   the bar, and its [MediaQuery] has the bottom padding removed. Under the
///   iOS rules the bar floats over the body, which fills the whole box, so
///   content scrolls under it. The body's [MediaQuery] bottom padding is
///   then the bar's height, so a scroll view pads its end clear of the bar.
/// * With [resizeToAvoidBottomInset], the body and the bar sit above the
///   keyboard, and the [MediaQuery] they see has the bottom view inset
///   removed.
/// * A bottom-aligned [ZamToast] shows above [bottomBar].
/// * Under the iOS rules of [ZamPlatform] a tap on the status bar scrolls the
///   [PrimaryScrollController] of the enclosing route to the top.
///
/// It adds no semantics node and no text style, so the root
/// [DefaultTextStyle] of `ZamApp` reaches the body unchanged.
class ZamScaffold extends StatelessWidget {
  /// Creates a screen frame around [body].
  const ZamScaffold({
    required this.body,
    this.bottomBar,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    super.key,
  });

  /// The primary content of the screen.
  ///
  /// It receives tight constraints for the area above [bottomBar], or for
  /// the whole box under the iOS rules.
  final Widget body;

  /// A widget shown at the bottom at its own height, such as a navigation
  /// bar. Under the iOS rules it floats over [body].
  final Widget? bottomBar;

  /// The fill behind [body] and [bottomBar].
  ///
  /// Defaults to the active palette's background.
  final Color? backgroundColor;

  /// Whether [body] and [bottomBar] move up when the keyboard opens.
  ///
  /// When true, the bottom view inset is applied as padding and removed from
  /// the [MediaQuery] below. When false, the keyboard covers the bottom of
  /// the screen and the body still sees the inset.
  final bool resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    // The inset can dip below zero for a frame while the iOS keyboard
    // closes, and padding must not be negative.
    final keyboardInset = resizeToAvoidBottomInset
        ? math.max<double>(0, media.viewInsets.bottom)
        : 0.0;
    final contentMedia = resizeToAvoidBottomInset
        ? media.removeViewInsets(removeBottom: true)
        : media;
    final bar = bottomBar;
    final platform = ZamTheme.maybeOf(context)?.platform ?? ZamPlatform.current;

    Widget content;
    if (bar == null) {
      content = MediaQuery(data: contentMedia, child: body);
    } else {
      // The bar sits at the bottom, so it never sees the status bar.
      final barChild = _ZamBottomBarRegion(
        child: MediaQuery(
          data: contentMedia.removePadding(removeTop: true),
          child: bar,
        ),
      );
      content = switch (platform) {
        ZamPlatform.android => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: MediaQuery(
                data: contentMedia.removePadding(removeBottom: true),
                child: body,
              ),
            ),
            barChild,
          ],
        ),
        ZamPlatform.ios => CustomMultiChildLayout(
          delegate: _ZamFloatingBarLayout(),
          children: [
            LayoutId(
              id: _ZamFloatingBarSlot.body,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final barHeight = constraints is _ZamBodyConstraints
                      ? constraints.barHeight
                      : 0.0;
                  return MediaQuery(
                    data: contentMedia.copyWith(
                      padding: contentMedia.padding.copyWith(
                        bottom: math.max(
                          contentMedia.padding.bottom,
                          barHeight,
                        ),
                      ),
                    ),
                    child: body,
                  );
                },
              ),
            ),
            LayoutId(id: _ZamFloatingBarSlot.bar, child: barChild),
          ],
        ),
      };
    }
    content = Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: content,
    );

    if (platform == ZamPlatform.ios) {
      content = Stack(
        fit: StackFit.expand,
        children: [
          content,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: media.padding.top,
            child: const _ZamStatusBarTapTarget(),
          ),
        ],
      );
    }

    return ColoredBox(
      color: backgroundColor ?? context.zamPalette.background,
      child: SizedBox.expand(child: content),
    );
  }
}

enum _ZamFloatingBarSlot { body, bar }

/// The body's constraints under a floating bar, carrying the bar's height to
/// the body's [LayoutBuilder].
class _ZamBodyConstraints extends BoxConstraints {
  _ZamBodyConstraints.tight(super.size, {required this.barHeight})
    : super.tight();

  final double barHeight;

  @override
  bool operator ==(Object other) =>
      other is _ZamBodyConstraints &&
      super == other &&
      other.barHeight == barHeight;

  @override
  int get hashCode => Object.hash(super.hashCode, barHeight);
}

/// Lays the bar out first at the bottom, then the body under it across the
/// whole box.
class _ZamFloatingBarLayout extends MultiChildLayoutDelegate {
  _ZamFloatingBarLayout();

  @override
  void performLayout(Size size) {
    final barSize = layoutChild(
      _ZamFloatingBarSlot.bar,
      BoxConstraints.tightFor(width: size.width).copyWith(
        maxHeight: size.height,
      ),
    );
    positionChild(
      _ZamFloatingBarSlot.bar,
      Offset(0, size.height - barSize.height),
    );
    layoutChild(
      _ZamFloatingBarSlot.body,
      _ZamBodyConstraints.tight(size, barHeight: barSize.height),
    );
    positionChild(_ZamFloatingBarSlot.body, Offset.zero);
  }

  @override
  bool shouldRelayout(_ZamFloatingBarLayout oldDelegate) => false;
}
