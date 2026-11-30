part of '../shell.dart';

/// A full-screen page route with the platform's page transition.
///
/// With [ZamPageTransition.platform], the default, the route follows the
/// `platform` of the [ZamTheme] above its navigator, or
/// [ZamPlatform.current] without one:
///
/// * Under the iOS rules the page slides in from the trailing edge over 500 ms
///   and the page below shifts by a third. A drag that starts in the leading
///   20 logical pixels pops the route interactively. The gesture is off for
///   the first route, for a [fullscreenDialog], when a [PopScope] blocks the
///   pop, and while another transition or gesture runs. It mirrors in
///   right-to-left layouts.
/// * Under the Android rules the page fades in while it slides in a short
///   distance, over 450 ms, and the system back button pops it.
///
/// When the platform asks to reduce motion ([MediaQueryData.disableAnimations]
/// above the navigator), pages appear and leave at once on both, and a
/// released iOS back swipe settles at once.
///
/// [transition] forces one of these on every platform, or turns the
/// animation off. `ZamApp` builds this route for its pages unless it is given
/// a `pageRouteBuilder`.
class ZamPageRoute<T> extends PageRoute<T> {
  /// Creates a page route that builds its page with [builder].
  ZamPageRoute({
    required this.builder,
    super.settings,
    this.maintainState = true,
    super.fullscreenDialog,
    this.transition = ZamPageTransition.platform,
  });

  /// Builds the page.
  final WidgetBuilder builder;

  @override
  final bool maintainState;

  /// How the page enters and leaves the screen.
  final ZamPageTransition transition;

  // The transition this route runs under the platform rules. The theme is
  // read without a dependency, because routes resolve outside a build.
  ZamPageTransition get _resolved => switch (transition) {
    ZamPageTransition.platform => switch (navigator?.context
            .getInheritedWidgetOfExactType<ZamTheme>()
            ?.data
            .platform ??
        ZamPlatform.current) {
      ZamPlatform.ios => ZamPageTransition.slide,
      ZamPlatform.android => ZamPageTransition.fade,
    },
    ZamPageTransition.slide ||
    ZamPageTransition.fade ||
    ZamPageTransition.none => transition,
  };

  // Whether the platform asks to reduce motion, read from the MediaQuery
  // above the navigator without a dependency, as [_resolved] reads the theme.
  bool get _reduceMotion =>
      navigator?.context
          .getInheritedWidgetOfExactType<MediaQuery>()
          ?.data
          .disableAnimations ??
      false;

  /// The platform's page transition time, or zero when the platform asks to
  /// reduce motion, so the page appears and leaves at once.
  @override
  Duration get transitionDuration => _reduceMotion
      ? Duration.zero
      : switch (_resolved) {
          ZamPageTransition.slide =>
            ZamPlatformMetrics.ios.pageTransitionDuration,
          ZamPageTransition.fade =>
            ZamPlatformMetrics.android.pageTransitionDuration,
          ZamPageTransition.platform || ZamPageTransition.none => Duration.zero,
        };

  // The controller takes its durations when the route is created, so they
  // are refreshed on push and pop to follow a Reduce Motion change since.
  @override
  TickerFuture didPush() {
    controller?.duration = transitionDuration;
    return super.didPush();
  }

  @override
  bool didPop(T? result) {
    controller?.reverseDuration = reverseTransitionDuration;
    return super.didPop(result);
  }

  /// While the iOS transition runs, the page below dims slightly, as it does
  /// under a `CupertinoPageRoute`.
  @override
  Color? get barrierColor =>
      _resolved == ZamPageTransition.slide && !fullscreenDialog
      ? ZamColorUtils.black.withValues(alpha: const ZamOpacityTokens().tint)
      : null;

  @override
  String? get barrierLabel => null;

  /// The dim fades in with the page and is gone once the page has settled,
  /// so a page that paints no background of its own does not stay dimmed.
  /// It returns while the page leaves or follows a back swipe.
  @override
  Widget buildModalBarrier() {
    final color = barrierColor;
    if (color == null || offstage) return super.buildModalBarrier();
    return AnimatedModalBarrier(
      color: _ZamTransitionDim(animation!, color, barrierCurve),
      dismissible: barrierDismissible,
      semanticsLabel: barrierLabel,
      barrierSemanticsDismissible: semanticsDismissible,
    );
  }

  /// The page below only moves with a page that runs the same transition,
  /// and never under a fullscreen dialog.
  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is ZamPageRoute &&
      !nextRoute.fullscreenDialog &&
      nextRoute._resolved == _resolved &&
      _resolved != ZamPageTransition.none;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: builder(context),
    );
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    switch (_resolved) {
      case ZamPageTransition.slide:
        return _ZamSlidePageTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          fullscreenDialog: fullscreenDialog,
          // Under the finger the page follows the drag without curves.
          linear: popGestureInProgress,
          child: fullscreenDialog
              ? child
              : _ZamBackGestureDetector<T>(
                  enabledCallback: () => popGestureEnabled,
                  onStartPopGesture: _startPopGesture,
                  child: child,
                ),
        );
      case ZamPageTransition.fade:
        return _ZamFadePageTransition(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          backgroundColor: _background(context),
          child: child,
        );
      case ZamPageTransition.platform:
      case ZamPageTransition.none:
        return child;
    }
  }

  _ZamBackGestureController<T> _startPopGesture() {
    assert(popGestureEnabled, 'The back gesture started while disabled.');
    return _ZamBackGestureController<T>(
      navigator: navigator!,
      controller: controller!,
      getIsActive: () => isActive,
      getIsCurrent: () => isCurrent,
      // After release the page settles at once under Reduce Motion. The
      // drag itself still follows the finger.
      settleDuration: _reduceMotion
          ? Duration.zero
          : ZamDurationToken.medium3.duration,
    );
  }

  // The fill behind two fading pages, so the gap between them is never black.
  static Color _background(BuildContext context) {
    final theme = ZamTheme.maybeOf(context);
    final shad = ZamTheme.maybeShadOf(context);
    if (theme == null || shad == null) return ZamColorUtils.transparent;
    return theme.palette(shad.brightness).background;
  }

  @override
  String get debugLabel => '${super.debugLabel}(${settings.name})';
}

// The barrier color of [ZamPageRoute]: [color] faded in along [curve] while
// the route's animation runs, and none once it has completed. Color.lerp from
// null scales only the alpha, as the ModalRoute barrier's ColorTween does.
class _ZamTransitionDim extends Animation<Color?>
    with AnimationWithParentMixin<double> {
  _ZamTransitionDim(this.parent, this.color, this.curve);

  @override
  final Animation<double> parent;
  final Color color;
  final Curve curve;

  @override
  Color? get value => parent.isCompleted
      ? null
      : Color.lerp(null, color, curve.transform(parent.value));
}
