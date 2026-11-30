part of '../components.dart';

/// Toast manager utility for displaying token-styled overlay notifications.
abstract final class ZamToast {
  /// Displays a toast notification with specified [variant], [title], and optional [description].
  ///
  /// The toast follows the platform rules of the theme
  /// ([ZamThemeData.platform]): on iOS a capsule slides down below the status
  /// bar, and on Android a snack bar slides up above the bottom safe area, a
  /// [ZamScaffold.bottomBar] and the keyboard.
  /// [alignment] defaults to [ZamPlatformMetrics.toastAlignment]. [action]
  /// sits at the trailing end. [duration] defaults to the theme's toast
  /// duration, four seconds.
  ///
  /// Screen readers hear the [title], followed by the [description] when it is
  /// a [Text].
  static void show(
    BuildContext context, {
    required String title,
    ZamToastVariant variant = ZamToastVariant.info,
    Widget? description,
    Widget? action,
    Duration? duration,
    Alignment? alignment,
  }) {
    final theme = context.zam;
    final effectiveAlignment = alignment ?? theme.metrics.toastAlignment;
    final style = theme.toastStyle(ShadTheme.of(context).brightness, variant);
    final descriptionText = description is Text ? description.data : null;
    _announce(
      context,
      [
        title,
        if (descriptionText != null && descriptionText.isNotEmpty)
          descriptionText,
      ].join('. '),
    );
    final toaster = ShadToaster.of(context);
    final place = _placement(toaster, effectiveAlignment, null);
    toaster.show(
      ShadToast(
        title: ZamToastContent(
          style: style,
          title: title,
          description: description,
          action: action,
        ),
        displayDuration:
            duration ??
            (variant == ZamToastVariant.progress
                ? theme.motion.progressToast
                : theme.motion.toastDefault),
        alignment: effectiveAlignment,
        offset: place.offset,
        animateIn: _effects(context, place, entering: true),
        animateOut: _effects(context, place, entering: false),
        closeIcon: const SizedBox.shrink(),
        padding: theme.insets.zero,
        border: ShadBorder.none,
        radius: theme.radius.zero,
        shadows: const [],
        backgroundColor: theme.colors.transparent,
      ),
    );
  }

  /// Displays [content] as a toast, with none of the kit's own toast styling.
  ///
  /// The toast has no padding, border, radius, shadow, background or close
  /// icon, so [content] draws all of it. Unstyled text in [content] uses the
  /// app's default text style.
  ///
  /// [alignment] places the toast and defaults to
  /// [ZamPlatformMetrics.toastAlignment]. The toast always clears the safe
  /// area, and a bottom toast also clears a [ZamScaffold.bottomBar] and the
  /// keyboard, as [show] places it. [offset] moves it further: its dx is
  /// added to the 16 side margin and its dy to the gap from the edge.
  /// [constraints] limit its size.
  /// [duration] defaults to the theme's toast duration.
  ///
  /// Nothing is announced to screen readers unless [semanticLabel] is set, so
  /// pass the words the toast shows.
  static void showCustom(
    BuildContext context, {
    required Widget content,
    Duration? duration,
    Alignment? alignment,
    Offset? offset,
    BoxConstraints? constraints,
    String? semanticLabel,
  }) {
    final theme = context.zam;
    final effectiveAlignment = alignment ?? theme.metrics.toastAlignment;
    if (semanticLabel != null && semanticLabel.isNotEmpty) {
      _announce(context, semanticLabel);
    }
    final toaster = ShadToaster.of(context);
    final place = _placement(toaster, effectiveAlignment, offset);
    toaster.show(
      ShadToast.raw(
        variant: ShadToastVariant.primary,
        title: content,
        displayDuration: duration ?? theme.motion.toastDefault,
        alignment: effectiveAlignment,
        animateIn: _effects(context, place, entering: true),
        animateOut: _effects(context, place, entering: false),
        offset: place.offset,
        constraints: constraints,
        closeIcon: const SizedBox.shrink(),
        showCloseIconOnlyWhenHovered: false,
        padding: theme.insets.zero,
        actionPadding: theme.insets.zero,
        border: ShadBorder.none,
        radius: theme.radius.zero,
        shadows: const [],
        backgroundColor: theme.colors.transparent,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.max,
        titleStyle: DefaultTextStyle.of(context).style,
      ),
    );
  }

  /// Hides the toast that is on screen.
  ///
  /// The future completes when the exit animation ends.
  static Future<void> hide(BuildContext context) =>
      ShadToaster.of(context).hide();

  /// Where a toast at [alignment] sits: 16 from its edge plus [extra], and
  /// moved clear of what covers that edge.
  ///
  /// A top toast keeps clear of the status bar. A bottom toast keeps clear of
  /// the highest of the safe area, the highest [ZamScaffold.bottomBar] on
  /// screen and the keyboard. The toaster pads the toast by [offset] on both
  /// sides of the screen, so a large one would squeeze it, and the
  /// clearance is a [lift] that moves the toast layer instead. A centred
  /// toast without [extra] keeps shad's default offset.
  ///
  /// ponytail: the toaster places a toast once, so a keyboard that opens or
  /// closes while the toast shows does not move it. Track the view insets in
  /// the toast layer if that matters.
  static ({Alignment alignment, Offset? offset, double lift}) _placement(
    ShadToasterState toaster,
    Alignment alignment,
    Offset? extra,
  ) {
    // shad's own edge gap.
    const gap = 16.0;
    final media = MediaQuery.of(toaster.context);
    final double lift;
    if (alignment.y < 0) {
      lift = media.padding.top;
    } else if (alignment.y > 0) {
      final area = toaster.context.findRenderObject();
      final bar = area is RenderBox ? zamBottomBarClearance(area) : 0.0;
      lift = -math.max(
        media.padding.bottom,
        math.max(bar, media.viewInsets.bottom),
      );
    } else {
      return (
        alignment: alignment,
        offset: extra == null ? null : const Offset(gap, gap) + extra,
        lift: 0,
      );
    }
    return (
      alignment: alignment,
      offset: const Offset(gap, gap) + (extra ?? Offset.zero),
      lift: lift,
    );
  }

  /// How far a toast travels as it enters or leaves, as a share of the
  /// toast layer's height, which is the screen.
  static const double _travel = 0.1;

  /// The toast slides in from its edge and fades in, eased out, and leaves
  /// the same way, eased in. Under reduced motion it appears and leaves at
  /// once.
  ///
  /// Both directions take the same 250 milliseconds: the toaster restarts its
  /// controller when the duration changes, which would cancel the exit.
  static List<ShadAnimEffect<dynamic>> _effects(
    BuildContext context,
    ({Alignment alignment, Offset? offset, double lift}) place, {
    required bool entering,
  }) {
    final alignment = place.alignment;
    final motion = context.zam.motion;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : ZamDurationToken.medium1.duration;
    final curve = entering
        ? motion.emphasizedDecelerated.curve
        : motion.emphasizedAccelerated.curve;
    final away = Offset(0, alignment.y.sign * _travel);
    return [
      FadeEffect(
        begin: entering ? 0 : 1,
        end: entering ? 1 : 0,
        duration: duration,
        curve: curve,
      ),
      SlideEffect(
        begin: entering ? away : Offset.zero,
        end: entering ? Offset.zero : away,
        duration: duration,
        curve: curve,
      ),
      // The clearance, the same at every point of the animation. It moves
      // the toast's hit area with it.
      MoveEffect(
        begin: Offset(0, place.lift),
        end: Offset(0, place.lift),
        duration: duration,
      ),
    ];
  }

  /// Announces [message] to screen readers, which do not read the toast layer
  /// when a toast appears.
  static void _announce(BuildContext context, String message) {
    final view = View.maybeOf(context);
    if (view == null) return;
    SemanticsService.sendAnnouncement(
      view,
      message,
      Directionality.of(context),
    ).ignore();
  }
}
